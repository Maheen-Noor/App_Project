import 'package:flutter/foundation.dart';

import '../domain/interview.dart';
import '../domain/repositories/interview_repository.dart';
import '../domain/usecases/interview_usecases.dart';

class InterviewViewModel extends ChangeNotifier {
  InterviewViewModel(InterviewRepository repository)
    : _create = CreateInterview(repository),
      _watchCompany = WatchCompanyInterviews(repository),
      _watchStudent = WatchStudentInterviews(repository);

  final CreateInterview _create;
  final WatchCompanyInterviews _watchCompany;
  final WatchStudentInterviews _watchStudent;

  Future<String> create(Interview interview) => _create(interview);
  Stream<List<Interview>> watchForCompany(String companyId) =>
      _watchCompany(companyId);
  Stream<List<Interview>> watchForStudent(String studentId) =>
      _watchStudent(studentId);
}
