import '../interview.dart';

abstract class InterviewRepository {
  Future<String> create(Interview interview);
  Stream<List<Interview>> watchForCompany(String companyId);
  Stream<List<Interview>> watchForStudent(String studentId);
}
