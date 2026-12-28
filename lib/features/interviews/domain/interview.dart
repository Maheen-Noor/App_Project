class InterviewStatus {
  const InterviewStatus._();

  static const invited = 'invited';
  static const accepted = 'accepted';
  static const declined = 'declined';
  static const rescheduleRequested = 'reschedule_requested';
}

class InterviewConflictException implements Exception {
  const InterviewConflictException(this.message);

  final String message;

  @override
  String toString() => message;
}

class Interview {
  const Interview({
    this.id = '',
    required this.companyId,
    required this.companyName,
    required this.studentId,
    required this.studentName,
    required this.scheduledAt,
    this.status = InterviewStatus.invited,
    this.requestedAt,
    this.statusBeforeRequest,
    this.createdAt,
    this.updatedAt,
    this.reminderSentAt,
  });

  static const duration = Duration(minutes: 60);
  static const activeStatuses = {
    InterviewStatus.invited,
    InterviewStatus.accepted,
    InterviewStatus.rescheduleRequested,
  };

  final String id;
  final String companyId;
  final String companyName;
  final String studentId;
  final String studentName;
  final DateTime scheduledAt;
  final String status;
  final DateTime? requestedAt;
  final String? statusBeforeRequest;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? reminderSentAt;

  Interview copyWith({
    String? id,
    String? companyId,
    String? companyName,
    String? studentId,
    String? studentName,
    DateTime? scheduledAt,
    String? status,
    DateTime? requestedAt,
    String? statusBeforeRequest,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? reminderSentAt,
    bool clearRequest = false,
  }) => Interview(
    id: id ?? this.id,
    companyId: companyId ?? this.companyId,
    companyName: companyName ?? this.companyName,
    studentId: studentId ?? this.studentId,
    studentName: studentName ?? this.studentName,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    status: status ?? this.status,
    requestedAt: clearRequest ? null : requestedAt ?? this.requestedAt,
    statusBeforeRequest:
        clearRequest ? null : statusBeforeRequest ?? this.statusBeforeRequest,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    reminderSentAt: reminderSentAt ?? this.reminderSentAt,
  );
}
