import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/interview.dart';
import '../models/interview_model.dart';

class InterviewFirestoreDatasource {
  InterviewFirestoreDatasource({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection('interviews');

  Future<String> create(Interview interview) async {
    final ref = await _collection.add({
      ...InterviewModel(
        companyId: interview.companyId,
        companyName: interview.companyName,
        studentId: interview.studentId,
        studentName: interview.studentName,
        scheduledAt: interview.scheduledAt,
        status: InterviewStatus.invited,
      ).toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<List<Interview>> watchForCompany(String companyId) =>
      _watch('companyId', companyId);

  Stream<List<Interview>> watchForStudent(String studentId) =>
      _watch('studentId', studentId);

  Future<void> respondToInvite({
    required String interviewId,
    required String studentId,
    required String status,
  }) => _db.runTransaction((transaction) async {
    final ref = _collection.doc(interviewId);
    final snapshot = await transaction.get(ref);
    final data = snapshot.data();
    if (data == null || data['studentId'] != studentId) {
      throw StateError('This interview invite is not available to this student.');
    }
    if (data['status'] != InterviewStatus.invited ||
        ![InterviewStatus.accepted, InterviewStatus.declined].contains(status)) {
      throw StateError('This interview invite can no longer be changed.');
    }
    transaction.update(ref, {
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  Future<void> requestNewTime({
    required String interviewId,
    required String studentId,
    required DateTime requestedAt,
  }) => _db.runTransaction((transaction) async {
    final ref = _collection.doc(interviewId);
    final snapshot = await transaction.get(ref);
    final data = snapshot.data();
    if (data == null || data['studentId'] != studentId) {
      throw StateError('This interview is not available to this student.');
    }
    final status = data['status'];
    if (status != InterviewStatus.invited &&
        status != InterviewStatus.accepted) {
      throw StateError('A new time cannot be requested for this interview.');
    }
    if (!requestedAt.isAfter(DateTime.now())) {
      throw ArgumentError.value(requestedAt, 'requestedAt', 'Must be in the future.');
    }
    transaction.update(ref, {
      'status': InterviewStatus.rescheduleRequested,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'statusBeforeRequest': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  Future<void> respondToTimeRequest({
    required String interviewId,
    required String companyId,
    required bool approve,
  }) => _db.runTransaction((transaction) async {
    final ref = _collection.doc(interviewId);
    final snapshot = await transaction.get(ref);
    final data = snapshot.data();
    if (data == null || data['companyId'] != companyId) {
      throw StateError('This time request is not available to this company.');
    }
    if (data['status'] != InterviewStatus.rescheduleRequested) {
      throw StateError('This interview has no pending time request.');
    }
    final previousStatus = data['statusBeforeRequest'];
    if (previousStatus != InterviewStatus.invited &&
        previousStatus != InterviewStatus.accepted) {
      throw StateError('The previous interview status is invalid.');
    }
    transaction.update(ref, {
      'status': approve ? InterviewStatus.accepted : previousStatus,
      if (approve) 'scheduledAt': data['requestedAt'],
      'requestedAt': null,
      'statusBeforeRequest': null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  Stream<List<Interview>> _watch(String participantField, String uid) =>
      _collection
          .where(participantField, isEqualTo: uid)
          .snapshots()
          .map((snapshot) {
            final interviews = snapshot.docs
                .map((doc) => InterviewModel.fromMap(doc.id, doc.data()))
                .toList();
            interviews.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
            return interviews;
          });
}
