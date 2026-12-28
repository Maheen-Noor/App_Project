const test = require("node:test");
const assert = require("node:assert/strict");
const {
  InterviewRequestError,
  hasInterviewClash,
  studentInviteDecision,
  studentTimeRequest,
  companyTimeDecision,
} = require("../interview_logic");

const now = new Date("2026-01-01T08:00:00.000Z");
const at = (hours, minutes = 0) =>
  new Date(Date.UTC(2026, 0, 1, hours, minutes));

test("overlapping 60-minute interviews clash but back-to-back interviews do not", () => {
  const existing = [{
    id: "existing",
    status: "accepted",
    scheduledAt: at(10),
  }];
  assert.equal(hasInterviewClash(at(10, 59), existing), true);
  assert.equal(hasInterviewClash(at(11), existing), false);
});

test("active proposed times reserve a slot; declined and excluded interviews do not", () => {
  const requested = [{
    id: "reschedule",
    status: "reschedule_requested",
    scheduledAt: at(10),
    requestedAt: at(14),
  }];
  const declined = [{
    id: "declined",
    status: "declined",
    scheduledAt: at(14),
  }];
  assert.equal(hasInterviewClash(at(14, 30), requested), true);
  assert.equal(hasInterviewClash(at(14), declined), false);
  assert.equal(hasInterviewClash(at(10), requested, "reschedule"), false);
});

test("students can accept or decline only a pending invite", () => {
  const invite = {status: "invited", scheduledAt: at(10)};
  assert.deepEqual(studentInviteDecision(invite, "accepted", now), {
    status: "accepted",
  });
  assert.deepEqual(studentInviteDecision(invite, "declined", now), {
    status: "declined",
  });
  assert.throws(
    () => studentInviteDecision({...invite, status: "accepted"}, "declined", now),
    InterviewRequestError,
  );
  assert.throws(
    () => studentInviteDecision(invite, "accepted", at(11)),
    InterviewRequestError,
  );
});

test("company approval changes the scheduled time and declining restores prior status", () => {
  const request = {
    status: "reschedule_requested",
    statusBeforeRequest: "accepted",
    scheduledAt: at(10),
    requestedAt: at(14),
  };
  assert.deepEqual(companyTimeDecision(request, true, now), {
    status: "accepted",
    scheduledAt: at(14),
    requestedAt: null,
    statusBeforeRequest: null,
  });
  assert.deepEqual(companyTimeDecision(request, false, now), {
    status: "accepted",
    requestedAt: null,
    statusBeforeRequest: null,
  });
});

test("a student time request keeps the previous state for a company decision", () => {
  const update = studentTimeRequest(
    {status: "invited"},
    at(14),
    now,
  );
  assert.deepEqual(update, {
    status: "reschedule_requested",
    requestedAt: at(14),
    statusBeforeRequest: "invited",
  });
  assert.throws(
    () => studentTimeRequest({status: "declined"}, at(14), now),
    InterviewRequestError,
  );
  assert.throws(
    () => studentTimeRequest({status: "accepted"}, now, now),
    InterviewRequestError,
  );
});
