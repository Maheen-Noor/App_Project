import '../interview.dart';

abstract class InterviewRepository {
  Future<String> create(Interview interview);
  Stream<List<Interview>> watchForCompany(String companyId);
  Stream<List<Interview>> watchForStudent(String studentId);
  Future<void> respondToInvite({
    required String interviewId,
    required String studentId,
    required String status,
  });
  Future<void> requestNewTime({
    required String interviewId,
    required String studentId,
    required DateTime requestedAt,
  });
  Future<void> respondToTimeRequest({
    required String interviewId,
    required String companyId,
    required bool approve,
  });
}
