import '../../domain/interview.dart';
import '../../domain/repositories/interview_repository.dart';
import '../datasources/interview_firestore_datasource.dart';

class InterviewRepositoryImpl implements InterviewRepository {
  InterviewRepositoryImpl(this._datasource);

  final InterviewFirestoreDatasource _datasource;

  @override
  Future<String> create(Interview interview) => _datasource.create(interview);

  @override
  Stream<List<Interview>> watchForCompany(String companyId) =>
      _datasource.watchForCompany(companyId);

  @override
  Stream<List<Interview>> watchForStudent(String studentId) =>
      _datasource.watchForStudent(studentId);
}
