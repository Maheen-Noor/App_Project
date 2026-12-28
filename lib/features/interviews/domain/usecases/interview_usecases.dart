import '../interview.dart';
import '../repositories/interview_repository.dart';

class CreateInterview {
  const CreateInterview(this._repository);
  final InterviewRepository _repository;

  Future<String> call(Interview interview) => _repository.create(interview);
}

class WatchCompanyInterviews {
  const WatchCompanyInterviews(this._repository);
  final InterviewRepository _repository;

  Stream<List<Interview>> call(String companyId) =>
      _repository.watchForCompany(companyId);
}

class WatchStudentInterviews {
  const WatchStudentInterviews(this._repository);
  final InterviewRepository _repository;

  Stream<List<Interview>> call(String studentId) =>
      _repository.watchForStudent(studentId);
}
