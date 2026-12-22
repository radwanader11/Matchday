import 'package:url_launcher/url_launcher.dart';

class VideoCallService {
  static Future<bool> startCall({
    required String user1,
    required String user2,
    String? receiverName,
  }) async {
    final url = Uri.parse('https://meet.google.com/new');

    return launchUrl(url, mode: LaunchMode.externalApplication);
  }

  static Future<bool> joinCall({
    required String chatId,
    required String callId,
  }) async {
    final url = Uri.parse('https://meet.google.com/');

    return launchUrl(url, mode: LaunchMode.externalApplication);
  }
}
