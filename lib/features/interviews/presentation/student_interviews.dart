import 'package:flutter/material.dart';

import '../../../data/store.dart';
import '../../../shared/widgets/pieces.dart';
import '../../../shared/widgets/states.dart';
import '../data/datasources/interview_firestore_datasource.dart';
import '../data/repositories/interview_repository_impl.dart';
import '../domain/interview.dart';
import 'interview_view_model.dart';

class StudentInterviewsPage extends StatefulWidget {
  const StudentInterviewsPage({super.key});

  @override
  State<StudentInterviewsPage> createState() => _StudentInterviewsPageState();
}

class _StudentInterviewsPageState extends State<StudentInterviewsPage> {
  late final _viewModel = InterviewViewModel(
    InterviewRepositoryImpl(InterviewFirestoreDatasource()),
  );
  bool _busy = false;

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _respond(
    Interview interview,
    String studentId,
    String status,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _viewModel.respondToInvite(
        interviewId: interview.id,
        studentId: studentId,
        status: status,
      );
      if (mounted) _showMessage(
        status == InterviewStatus.accepted
            ? 'Interview accepted.'
            : 'Interview declined.',
      );
    } catch (error) {
      if (mounted) _showMessage('Could not update interview: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _requestTime(Interview interview, String studentId) async {
    final initial = interview.scheduledAt.isAfter(DateTime.now())
        ? interview.scheduledAt
        : DateTime.now().add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted || _busy) return;

    final requestedAt = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!requestedAt.isAfter(DateTime.now())) {
      _showMessage('Choose a future date and time.');
      return;
    }
    setState(() => _busy = true);
    try {
      await _viewModel.requestTime(
        interviewId: interview.id,
        studentId: studentId,
        requestedAt: requestedAt,
      );
      if (mounted) _showMessage('Your new time was sent to the company.');
    } catch (error) {
      if (mounted) _showMessage('Could not request a new time: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
    return TPage(
      title: 'My interviews',
      subtitle: 'Review invitations and respond or suggest another time.',
      tag: 'STUDENT / INTERVIEWS',
      children: [
        if (store.uid == null)
          const EmptyState(
            icon: Icons.event_busy_outlined,
            title: 'Sign in required',
            message: 'Sign in to review interview invitations.',
          )
        else
          StreamBuilder<List<Interview>>(
            stream: _viewModel.watchForStudent(store.uid!),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return TCard(
                  child: Text('Could not load interviews: ${snapshot.error}'),
                );
              }
              final interviews = snapshot.data ?? const <Interview>[];
              if (snapshot.connectionState == ConnectionState.waiting &&
                  interviews.isEmpty) {
                return const SkeletonList(count: 2);
              }
              if (interviews.isEmpty) {
                return const EmptyState(
                  icon: Icons.event_available_outlined,
                  title: 'No interview invites',
                  message: 'Company interview invitations will appear here.',
                );
              }
              return Column(
                children: [
                  for (final interview in interviews)
                    _interviewCard(interview, store.uid!),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _interviewCard(Interview interview, String studentId) {
    final waitingForCompany =
        interview.status == InterviewStatus.rescheduleRequested;
    return TCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            interview.companyName,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '${_dateLabel(context, interview.scheduledAt)} · '
            '${_timeLabel(context, interview.scheduledAt)} · '
            '${interview.status.replaceAll('_', ' ')}',
          ),
          if (waitingForCompany && interview.requestedAt != null) ...[
            const SizedBox(height: 6),
            secondary(
              'Proposed: ${_dateLabel(context, interview.requestedAt!)} · '
              '${_timeLabel(context, interview.requestedAt!)} '
              '(waiting for company approval)',
            ),
          ],
          if (interview.status == InterviewStatus.invited ||
              interview.status == InterviewStatus.accepted) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (interview.status == InterviewStatus.invited)
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () => _respond(
                              interview,
                              studentId,
                              InterviewStatus.accepted,
                            ),
                    child: const Text('Accept'),
                  ),
                if (interview.status == InterviewStatus.invited)
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => _respond(
                              interview,
                              studentId,
                              InterviewStatus.declined,
                            ),
                    child: const Text('Decline'),
                  ),
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _requestTime(interview, studentId),
                  icon: const Icon(Icons.schedule_outlined),
                  label: const Text('Request another time'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
