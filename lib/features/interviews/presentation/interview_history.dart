import 'package:flutter/material.dart';

import '../../../core/router.dart';
import '../../../data/store.dart';
import '../../../shared/widgets/pieces.dart';
import '../../../shared/widgets/states.dart';
import '../data/datasources/interview_firestore_datasource.dart';
import '../data/repositories/interview_repository_impl.dart';
import '../domain/interview.dart';
import 'interview_view_model.dart';

class InterviewHistoryPage extends StatefulWidget {
  const InterviewHistoryPage({super.key});

  @override
  State<InterviewHistoryPage> createState() => _InterviewHistoryPageState();
}

class _InterviewHistoryPageState extends State<InterviewHistoryPage> {
  late final _viewModel = InterviewViewModel(
    InterviewRepositoryImpl(InterviewFirestoreDatasource()),
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  String _dateLabel(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(context).formatFullDate(date.toLocal());

  String _timeLabel(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(date.toLocal()),
      );

  @override
  Widget build(BuildContext context) {
    final store = TalaashScope.of(context);
    final isCompany = store.role == 'client';
    final uid = store.uid;
    return TPage(
      title: 'Interview history',
      subtitle: isCompany
          ? 'Review interview invites with students.'
          : 'Review your interview invitations and responses.',
      tag: '${isCompany ? 'COMPANY' : 'STUDENT'} / INTERVIEW HISTORY',
      children: [
        TButton(
          'Reminder settings',
          outline: true,
          icon: Icons.notifications_active_outlined,
          onTap: () => Nav.go(context, 'interview_reminder_settings'),
        ),
        if (uid == null)
          const EmptyState(
            icon: Icons.event_busy_outlined,
            title: 'Sign in required',
            message: 'Sign in to see interview history.',
          )
        else
          StreamBuilder<List<Interview>>(
            stream: isCompany
                ? _viewModel.watchForCompany(uid)
                : _viewModel.watchForStudent(uid),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return TCard(
                  child: Text('Could not load interview history: ${snapshot.error}'),
                );
              }
              final interviews = [...?snapshot.data]
                ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
              if (snapshot.connectionState == ConnectionState.waiting &&
                  interviews.isEmpty) {
                return const SkeletonList(count: 2);
              }
              if (interviews.isEmpty) {
                return EmptyState(
                  icon: Icons.event_available_outlined,
                  title: 'No interview history',
                  message: 'Your interview invites and responses will appear here.',
                  ctaLabel: isCompany ? 'Schedule an interview' : 'My interviews',
                  onCta: () => Nav.go(
                    context,
                    isCompany ? 'company_interviews' : 'student_interviews',
                  ),
                );
              }
              return Column(
                children: [
                  for (final interview in interviews)
                    TCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_note_outlined),
                        title: Text(
                          isCompany
                              ? interview.studentName
                              : interview.companyName,
                        ),
                        subtitle: Text(
                          '${_dateLabel(context, interview.scheduledAt)} · '
                          '${_timeLabel(context, interview.scheduledAt)}\n'
                          '${interview.status.replaceAll('_', ' ')}',
                        ),
                        isThreeLine: true,
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}
