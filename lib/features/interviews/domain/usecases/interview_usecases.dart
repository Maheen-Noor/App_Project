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

class RespondToInterviewInvite {
  const RespondToInterviewInvite(this._repository);
  final InterviewRepository _repository;

  Future<void> call({
    required String interviewId,
    required String studentId,
    required String status,
  }) => _repository.respondToInvite(
    interviewId: interviewId,
    studentId: studentId,
    status: status,
  );
}

class RequestInterviewTime {
  const RequestInterviewTime(this._repository);
  final InterviewRepository _repository;

  Future<void> call({
    required String interviewId,
    required String studentId,
    required DateTime requestedAt,
  }) => _repository.requestNewTime(
    interviewId: interviewId,
    studentId: studentId,
    requestedAt: requestedAt,
  );
}

class RespondToInterviewTimeRequest {
  const RespondToInterviewTimeRequest(this._repository);
  final InterviewRepository _repository;

  Future<void> call({
    required String interviewId,
    required String companyId,
    required bool approve,
  }) => _repository.respondToTimeRequest(
    interviewId: interviewId,
    companyId: companyId,
    approve: approve,
  );
}
