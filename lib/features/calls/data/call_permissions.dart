import 'package:permission_handler/permission_handler.dart';

/// Returns null when allowed, otherwise the message to show.
Future<String?> requestCallPermissions({required bool video}) async {
  final asked = [Permission.microphone, if (video) Permission.camera];
  final results = await asked.request();
  if (results.values.every((status) => status.isGranted)) return null;
  return video
      ? 'Allow camera and microphone in Settings to make video calls.'
      : 'Allow the microphone in Settings to make audio calls.';
}
