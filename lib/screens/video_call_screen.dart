import 'package:url_launcher/url_launcher.dart';

class VideoCallService {
  static Future<bool> startCall({
    required String user1,
    required String user2,
  }) async {
    final url = Uri.parse('https://meet.google.com/new');

    return launchUrl(url, mode: LaunchMode.externalApplication);
  }
}
