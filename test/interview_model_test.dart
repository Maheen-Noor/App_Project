import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talaash_app/features/interviews/data/models/interview_model.dart';
import 'package:talaash_app/features/interviews/domain/interview.dart';

void main() {
  final scheduledAt = DateTime.utc(2027, 4, 12, 9);

  test('interview model converts participant, schedule, and status fields', () {
    final model = InterviewModel(
      id: 'interview-1',
      companyId: 'company-1',
      companyName: 'Talaash Labs',
      studentId: 'student-1',
      studentName: 'A Student',
      scheduledAt: scheduledAt,
    );

    final data = model.toMap();
    final decoded = InterviewModel.fromMap('interview-1', data);

    expect(data['scheduledAt'], Timestamp.fromDate(scheduledAt));
    expect(decoded.id, 'interview-1');
    expect(decoded.companyId, 'company-1');
    expect(decoded.studentId, 'student-1');
    expect(decoded.scheduledAt, scheduledAt);
    expect(decoded.status, InterviewStatus.invited);
  });

  test('interview model round-trips a proposed time and status history', () {
    final model = InterviewModel(
      companyId: 'company-1',
      companyName: 'Talaash Labs',
      studentId: 'student-1',
      studentName: 'A Student',
      scheduledAt: scheduledAt,
      status: InterviewStatus.rescheduleRequested,
      requestedAt: scheduledAt.add(const Duration(days: 1)),
      statusBeforeRequest: InterviewStatus.accepted,
    );

    final decoded = InterviewModel.fromMap('interview-2', model.toMap());

    expect(decoded.requestedAt, scheduledAt.add(const Duration(days: 1)));
    expect(decoded.statusBeforeRequest, InterviewStatus.accepted);
  });

  test('copyWith can clear a completed reschedule request', () {
    final interview = Interview(
      companyId: 'company-1',
      companyName: 'Talaash Labs',
      studentId: 'student-1',
      studentName: 'A Student',
      scheduledAt: scheduledAt,
      status: InterviewStatus.rescheduleRequested,
      requestedAt: scheduledAt.add(const Duration(days: 1)),
      statusBeforeRequest: InterviewStatus.accepted,
    );

    final updated = interview.copyWith(
      status: InterviewStatus.accepted,
      scheduledAt: interview.requestedAt,
      clearRequest: true,
    );

    expect(updated.status, InterviewStatus.accepted);
    expect(updated.scheduledAt, scheduledAt.add(const Duration(days: 1)));
    expect(updated.requestedAt, isNull);
    expect(updated.statusBeforeRequest, isNull);
  });

  test('model rejects records without a scheduled timestamp', () {
    expect(
      () => InterviewModel.fromMap('broken', const {}),
      throwsFormatException,
    );
  });
}
