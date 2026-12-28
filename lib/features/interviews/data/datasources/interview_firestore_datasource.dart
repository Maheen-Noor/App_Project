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
