import 'call.dart';

/// Text shown for one row of the call history.
String callResult(Call call, String uid) {
  final mine = call.callerId == uid;
  return switch (call.status) {
    CallStatus.ended => formatDuration(call.duration),
    CallStatus.declined => 'Declined',
    CallStatus.missed => mine ? 'No answer' : 'Missed',
    CallStatus.ringing => 'Not answered',
    CallStatus.accepted => 'In progress',
  };
}

String formatDuration(Duration d) {
  final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '${d.inMinutes}:$seconds';
}

String formatCallTime(DateTime? time) {
  if (time == null) return 'Just now';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(time.day)}/${two(time.month)}/${time.year} '
      '${two(time.hour)}:${two(time.minute)}';
}
