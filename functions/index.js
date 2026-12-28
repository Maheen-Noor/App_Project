// Talaash push-notification sender (Cloud Functions, 2nd gen).
//
// Trigger: a new document in users/{uid}/notifications — exactly the
// documents the app already writes for applications, messages,
// endorsements, follows, milestones, premium and skill alerts.
// It reads the user's fcmTokens and sends one FCM push per device.
//
// DEPLOYMENT REQUIREMENT (honest status): Cloud Functions need the
// Firebase Blaze (pay-as-you-go) plan. On the free Spark plan this
// file cannot deploy; in-app notifications still work. When Ali
// upgrades:  cd functions && npm install && firebase deploy --only functions
// Free alternative: run this same logic on any always-on backend
// (e.g. a small VPS / Cloud Run) with a service-account key and a
// Firestore listener — no code change to the app is needed.
const {onDocumentCreated} = require("firebase-functions/v2/firestore");
const {onRequest} = require("firebase-functions/v2/https");
const {onSchedule} = require("firebase-functions/v2/scheduler");
const {initializeApp} = require("firebase-admin/app");
const {getAuth} = require("firebase-admin/auth");
const {FieldValue, Timestamp, getFirestore} =
  require("firebase-admin/firestore");
const {getMessaging} = require("firebase-admin/messaging");

initializeApp();

exports.sendPushOnNotification = onDocumentCreated(
  "users/{uid}/notifications/{notificationId}",
  async (event) => {
    const data = event.data && event.data.data();
    if (!data || !data.title) return;
    const uid = event.params.uid;
    const userSnap = await getFirestore().collection("users").doc(uid).get();
    const tokens = (userSnap.data() && userSnap.data().fcmTokens) || [];
    if (!tokens.length) return;
    const message = {
      tokens,
      notification: {title: "Talaash", body: String(data.title).slice(0, 200)},
      data: {route: data.route || "/notifications"},
    };
    const result = await getMessaging().sendEachForMulticast(message);
    // Drop dead tokens so the list stays clean.
    const dead = [];
    result.responses.forEach((r, i) => {
      if (!r.success && r.error &&
          r.error.code === "messaging/registration-token-not-registered") {
        dead.push(tokens[i]);
      }
    });
    if (dead.length) {
      const {FieldValue} = require("firebase-admin/firestore");
      await getFirestore().collection("users").doc(uid).update({
        fcmTokens: FieldValue.arrayRemove(...dead),
      });
    }
  },
);

const interviewDurationMs = 60 * 60 * 1000;
const activeInterviewStatuses = new Set([
  "invited",
  "accepted",
  "reschedule_requested",
]);

class InterviewRequestError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

function addInterviewNotification(
  transaction,
  uid,
  {title, route, actorId, actorName, type},
) {
  const ref = getFirestore()
    .collection("users")
    .doc(uid)
    .collection("notifications")
    .doc();
  transaction.set(ref, {
    title,
    route,
    actorId,
    actorName,
    actorPhoto: null,
    type,
    read: false,
    createdAt: FieldValue.serverTimestamp(),
  });
}

function requestDate(value, field) {
  if (typeof value !== "string") {
    throw new InterviewRequestError(400, `A valid ${field} is required.`);
  }
  const milliseconds = Date.parse(value);
  if (!Number.isFinite(milliseconds)) {
    throw new InterviewRequestError(400, `A valid ${field} is required.`);
  }
  return new Date(milliseconds);
}

function profileCanInteract(profile) {
  return profile &&
    profile.banned !== true &&
    profile.accountStatus !== "banned" &&
    !(profile.verificationMethod === "student_card" &&
      profile.verificationStatus !== "verified");
}

function dateFromFirestore(value) {
  return value && typeof value.toDate === "function" ? value.toDate() : null;
}

function overlapsInterview(start, otherStart) {
  return start.getTime() < otherStart.getTime() + interviewDurationMs &&
    otherStart.getTime() < start.getTime() + interviewDurationMs;
}

function assertNoInterviewClash(start, scheduleSnapshots, excludedId) {
  for (const snapshot of scheduleSnapshots) {
    for (const doc of snapshot.docs) {
      if (doc.id === excludedId) continue;
      const interview = doc.data();
      if (!activeInterviewStatuses.has(interview.status)) continue;
      const times = [
        dateFromFirestore(interview.scheduledAt),
        dateFromFirestore(interview.requestedAt),
      ];
      if (times.some((time) => time && overlapsInterview(start, time))) {
        throw new InterviewRequestError(
          409,
          "This time overlaps another active interview.",
        );
      }
    }
  }
}

async function lockParticipants(transaction, participantIds) {
  const db = getFirestore();
  const ids = [...new Set(participantIds)].sort();
  const refs = ids.map((uid) =>
    db.collection("interviewScheduleLocks").doc(uid));
  const snapshots = await Promise.all(refs.map((ref) => transaction.get(ref)));
  const scheduleSnapshots = await Promise.all(ids.map((uid) =>
    transaction.get(
      db.collection("interviews").where("companyId", "==", uid),
    )));
  const studentSnapshots = await Promise.all(ids.map((uid) =>
    transaction.get(
      db.collection("interviews").where("studentId", "==", uid),
    )));
  const changedAt = FieldValue.serverTimestamp();
  for (let index = 0; index < refs.length; index += 1) {
    const revision = snapshots[index].exists
      ? Number(snapshots[index].data().revision || 0) + 1
      : 1;
    transaction.set(refs[index], {revision, updatedAt: changedAt});
  }
  return [...scheduleSnapshots, ...studentSnapshots];
}

function requireProfile(snapshot, role) {
  if (!snapshot.exists || snapshot.data().role !== role ||
      !profileCanInteract(snapshot.data())) {
    throw new InterviewRequestError(
      403,
      `This ${role} account cannot manage interviews.`,
    );
  }
  if (role === "client" &&
      ["pending", "rejected"].includes(snapshot.data().companyStatus)) {
    throw new InterviewRequestError(
      403,
      "The company must be approved before managing interviews.",
    );
  }
  return snapshot.data();
}

function profileName(profile) {
  return String(profile.company || "").trim() ||
    String(profile.name || "").trim();
}

exports.manageInterview = onRequest(
  {region: "us-central1", cors: true},
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({error: "Use POST to manage interviews."});
      return;
    }
    try {
      const authorization = req.get("authorization") || "";
      const match = authorization.match(/^Bearer (.+)$/i);
      if (!match) {
        throw new InterviewRequestError(401, "Sign in to manage interviews.");
      }
      const token = await getAuth().verifyIdToken(match[1]);
      const uid = token.uid;
      const body = req.body || {};
      const db = getFirestore();

      if (body.action === "create") {
        const studentId = String(body.studentId || "");
        const scheduledAt = requestDate(body.scheduledAt, "interview time");
        if (!studentId || studentId === uid || scheduledAt <= new Date()) {
          throw new InterviewRequestError(
            400,
            "Choose a different student and a future interview time.",
          );
        }
        const interviewRef = db.collection("interviews").doc();
        await db.runTransaction(async (transaction) => {
          const companyRef = db.collection("users").doc(uid);
          const studentRef = db.collection("users").doc(studentId);
          const [companySnap, studentSnap] = await Promise.all([
            transaction.get(companyRef),
            transaction.get(studentRef),
          ]);
          const company = requireProfile(companySnap, "client");
          const student = requireProfile(studentSnap, "student");
          const schedules = await lockParticipants(
            transaction,
            [uid, studentId],
          );
          assertNoInterviewClash(scheduledAt, schedules);
          transaction.set(interviewRef, {
            companyId: uid,
            companyName: profileName(company),
            studentId,
            studentName: profileName(student),
            scheduledAt: Timestamp.fromDate(scheduledAt),
            status: "invited",
            requestedAt: null,
            statusBeforeRequest: null,
            reminderSentAt: null,
            createdAt: FieldValue.serverTimestamp(),
            updatedAt: FieldValue.serverTimestamp(),
          });
          addInterviewNotification(transaction, studentId, {
            title: `${profileName(company)} invited you to an interview.`,
            route: "/student_interviews",
            actorId: uid,
            actorName: profileName(company),
            type: "interview_invite",
          });
        });
        res.status(201).json({id: interviewRef.id});
        return;
      }

      const interviewId = String(body.interviewId || "");
      if (!interviewId) {
        throw new InterviewRequestError(400, "An interview ID is required.");
      }
      const interviewRef = db.collection("interviews").doc(interviewId);
      let success = false;
      await db.runTransaction(async (transaction) => {
        const interviewSnap = await transaction.get(interviewRef);
        if (!interviewSnap.exists) {
          throw new InterviewRequestError(404, "Interview not found.");
        }
        const interview = interviewSnap.data();
        const participants = [interview.companyId, interview.studentId];
        if (!participants.includes(uid)) {
          throw new InterviewRequestError(
            403,
            "You are not a participant in this interview.",
          );
        }
        const userSnap = await transaction.get(db.collection("users").doc(uid));
        const role = uid === interview.companyId ? "client" : "student";
        const profile = requireProfile(userSnap, role);
        const schedules = await lockParticipants(transaction, participants);
        const updatedAt = FieldValue.serverTimestamp();

        if (body.action === "respond") {
          if (role !== "student" || interview.status !== "invited" ||
              !["accepted", "declined"].includes(body.status)) {
            throw new InterviewRequestError(
              409,
              "This invite can no longer be changed.",
            );
          }
          if (body.status === "accepted") {
            const scheduledAt = dateFromFirestore(interview.scheduledAt);
            if (!scheduledAt || scheduledAt <= new Date()) {
              throw new InterviewRequestError(
                409,
                "This interview time has already passed.",
              );
            }
            assertNoInterviewClash(scheduledAt, schedules, interviewId);
          }
          transaction.update(interviewRef, {
            status: body.status,
            updatedAt,
          });
          addInterviewNotification(transaction, interview.companyId, {
            title: `${profileName(profile)} ${body.status} the interview invite.`,
            route: "/company_interviews",
            actorId: uid,
            actorName: profileName(profile),
            type: body.status === "accepted"
              ? "interview_accepted"
              : "interview_declined",
          });
        } else if (body.action === "request_time") {
          if (role !== "student" ||
              !["invited", "accepted"].includes(interview.status)) {
            throw new InterviewRequestError(
              409,
              "A new time cannot be requested for this interview.",
            );
          }
          const requestedAt = requestDate(
            body.requestedAt,
            "requested interview time",
          );
          if (requestedAt <= new Date()) {
            throw new InterviewRequestError(
              400,
              "Choose a future interview time.",
            );
          }
          assertNoInterviewClash(requestedAt, schedules, interviewId);
          transaction.update(interviewRef, {
            status: "reschedule_requested",
            requestedAt: Timestamp.fromDate(requestedAt),
            statusBeforeRequest: interview.status,
            updatedAt,
          });
          addInterviewNotification(transaction, interview.companyId, {
            title: `${profileName(profile)} requested another interview time.`,
            route: "/company_interviews",
            actorId: uid,
            actorName: profileName(profile),
            type: "interview_reschedule_requested",
          });
        } else if (body.action === "respond_time") {
          if (role !== "client" ||
              interview.status !== "reschedule_requested") {
            throw new InterviewRequestError(
              409,
              "This interview has no pending time request.",
            );
          }
          const previousStatus = interview.statusBeforeRequest;
          if (!["invited", "accepted"].includes(previousStatus)) {
            throw new InterviewRequestError(
              409,
              "The previous interview status is invalid.",
            );
          }
          const approve = body.approve === true;
          if (typeof body.approve !== "boolean") {
            throw new InterviewRequestError(
              400,
              "Choose whether to approve the proposed time.",
            );
          }
          const requestedAt = dateFromFirestore(interview.requestedAt);
          if (approve) {
            if (!requestedAt || requestedAt <= new Date()) {
              throw new InterviewRequestError(
                409,
                "The proposed interview time has passed.",
              );
            }
            assertNoInterviewClash(requestedAt, schedules, interviewId);
          }
          transaction.update(interviewRef, {
            status: approve ? "accepted" : previousStatus,
            ...(approve ? {scheduledAt: Timestamp.fromDate(requestedAt)} : {}),
            requestedAt: null,
            statusBeforeRequest: null,
            updatedAt,
          });
          addInterviewNotification(transaction, interview.studentId, {
            title: approve
              ? "The company approved your new interview time."
              : "The company declined your new interview time.",
            route: "/student_interviews",
            actorId: uid,
            actorName: profileName(profile),
            type: approve
              ? "interview_reschedule_approved"
              : "interview_reschedule_declined",
          });
        } else {
          throw new InterviewRequestError(400, "Unknown interview action.");
        }
        success = true;
      });
      res.status(200).json({success});
    } catch (error) {
      const status = Number(error.status) || 500;
      if (status >= 500) console.error("Interview operation failed:", error);
      res.status(status).json({
        error: status >= 500
          ? "Interview could not be updated. Please try again."
          : error.message,
      });
    }
  },
);

exports.sendInterviewReminders = onSchedule(
  {schedule: "every 15 minutes", timeZone: "UTC"},
  async () => {
    const db = getFirestore();
    const now = new Date();
    const windowStart = Timestamp.fromDate(
      new Date(now.getTime() + 23.75 * 60 * 60 * 1000),
    );
    const windowEnd = Timestamp.fromDate(
      new Date(now.getTime() + 24.25 * 60 * 60 * 1000),
    );
    const upcoming = await db.collection("interviews")
      .where("scheduledAt", ">=", windowStart)
      .where("scheduledAt", "<=", windowEnd)
      .get();

    for (const candidate of upcoming.docs) {
      await db.runTransaction(async (transaction) => {
        const snapshot = await transaction.get(candidate.ref);
        if (!snapshot.exists) return;
        const interview = snapshot.data();
        if (interview.status !== "accepted" || interview.reminderSentAt) return;
        const scheduledAt = dateFromFirestore(interview.scheduledAt);
        if (!scheduledAt ||
            scheduledAt < windowStart.toDate() ||
            scheduledAt > windowEnd.toDate()) return;

        const updatedAt = FieldValue.serverTimestamp();
        transaction.update(candidate.ref, {
          reminderSentAt: updatedAt,
          updatedAt,
        });
        addInterviewNotification(transaction, interview.studentId, {
          title: `Reminder: your interview with ${interview.companyName} is in 24 hours.`,
          route: "/student_interviews",
          actorId: interview.companyId,
          actorName: interview.companyName,
          type: "interview_reminder",
        });
        addInterviewNotification(transaction, interview.companyId, {
          title: `Reminder: your interview with ${interview.studentName} is in 24 hours.`,
          route: "/company_interviews",
          actorId: interview.studentId,
          actorName: interview.studentName,
          type: "interview_reminder",
        });
      });
    }
  },
);
