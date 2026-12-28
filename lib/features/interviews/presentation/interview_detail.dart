import 'package:flutter/material.dart';

import '../../../data/store.dart';
import '../../../shared/widgets/pieces.dart';
import '../domain/interview.dart';

class InterviewDetailPage extends StatelessWidget {
  const InterviewDetailPage({super.key, required this.interview});

  final Interview interview;

  @override
  Widget build(BuildContext context) {
    final isCompany = TalaashScope.of(context).uid == interview.companyId;
    final date = interview.scheduledAt.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final status = interview.status.replaceAll('_', ' ');

    return TPage(
      title: 'Interview details',
      subtitle: 'Review the scheduled interview and its current status.',
      tag: 'INTERVIEW / DETAILS',
      children: [
        TCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(
                label: isCompany ? 'Student' : 'Company',
                value: isCompany ? interview.studentName : interview.companyName,
              ),
              const Divider(height: 28),
              _DetailRow(
                label: 'Date',
                value: localizations.formatFullDate(date),
              ),
              const SizedBox(height: 14),
              _DetailRow(
                label: 'Time',
                value:
                    '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date))} '
                    '(${Interview.duration.inMinutes} minutes)',
              ),
              const Divider(height: 28),
              _DetailRow(label: 'Status', value: status),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          color: context.mutedColor,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontSize: 17)),
    ],
  );
}
