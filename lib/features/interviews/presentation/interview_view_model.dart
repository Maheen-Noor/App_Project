import 'package:flutter/foundation.dart';

import '../domain/interview.dart';
import '../domain/repositories/interview_repository.dart';
import '../domain/usecases/interview_usecases.dart';

class InterviewViewModel extends ChangeNotifier {
  InterviewViewModel(InterviewRepository repository)
    : _create = CreateInterview(repository),
      _watchCompany = WatchCompanyInterviews(repository),
    _watchStudent = WatchStudentInterviews(repository),
    _respondToInvite = RespondToInterviewInvite(repository),
    _requestTime = RequestInterviewTime(repository),
    _respondToTimeRequest = RespondToInterviewTimeRequest(repository);

  final CreateInterview _create;
  final WatchCompanyInterviews _watchCompany;
  final WatchStudentInterviews _watchStudent;
  final RespondToInterviewInvite _respondToInvite;
  final RequestInterviewTime _requestTime;
  final RespondToInterviewTimeRequest _respondToTimeRequest;

  Future<String> create(Interview interview) => _create(interview);
  Stream<List<Interview>> watchForCompany(String companyId) =>
      _watchCompany(companyId);
  Stream<List<Interview>> watchForStudent(String studentId) =>
      _watchStudent(studentId);
  Future<void> respondToInvite({
    required String interviewId,
    required String studentId,
    required String status,
  }) => _respondToInvite(
    interviewId: interviewId,
    studentId: studentId,
    status: status,
  );
  Future<void> requestTime({
    required String interviewId,
    required String studentId,
    required DateTime requestedAt,
  }) => _requestTime(
    interviewId: interviewId,
    studentId: studentId,
    requestedAt: requestedAt,
  );
  Future<void> respondToTimeRequest({
    required String interviewId,
    required String companyId,
    required bool approve,
  }) => _respondToTimeRequest(
    interviewId: interviewId,
    companyId: companyId,
    approve: approve,
  );
}
