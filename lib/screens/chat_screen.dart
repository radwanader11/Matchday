import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/user_service.dart';
import '../services/chat_service.dart';

class ChatScreen extends StatelessWidget {
  ChatScreen({super.key});

  final UserService _userService = UserService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MatchDay Chat'),
        backgroundColor: const Color(0xFF101B2D),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _userService.getUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return const Center(child: Text('No other users found yet.'));
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final receiverId = user['id'].toString();
              final name = (user['name'] ?? '').toString().trim();
              final displayName = name.isEmpty ? 'Unknown User' : name;

              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(displayName),
                subtitle: const Text('Tap to start chatting'),
                trailing: const Icon(Icons.chat),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConversationScreen(
                        receiverId: receiverId,
                        receiverName: displayName,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class ConversationScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;

  const ConversationScreen({
    super.key,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  StreamSubscription? _readSubscription;

  bool _isSendingImage = false;
  bool _isStartingCall = false;

  @override
  void initState() {
    super.initState();

    _readSubscription = _chatService.getMessages(widget.receiverId).listen((_) {
      _chatService.markMessagesAsRead(widget.receiverId);
    });
  }

  // Open Google Meet.
  Future<void> _startVideoCall() async {
    if (_isStartingCall) return;

    setState(() => _isStartingCall = true);

    try {
      final url = Uri.parse('https://meet.google.com/new');

      final success = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Meet.')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Create your meeting, copy its link, and send it in this chat.',
            ),
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Video call error: $e')));
    } finally {
      if (mounted) {
        setState(() => _isStartingCall = false);
      }
    }
  }

  // Send text message.
  Future<void> _sendMessage() async {
    final text = _controller.text.trim();

    if (text.isEmpty) return;

    try {
      await _chatService.sendMessage(receiverId: widget.receiverId, text: text);

      _controller.clear();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to send: $e')));
    }
  }

  // Pick and send image.
  Future<void> _pickAndSendImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
      );

      if (image == null || !mounted) return;

      setState(() => _isSendingImage = true);

      await _chatService.sendImage(receiverId: widget.receiverId, image: image);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Image sent successfully!')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to send image: $e')));
    } finally {
      if (mounted) {
        setState(() => _isSendingImage = false);
      }
    }
  }

  // Detect Google Meet link in a message.
  String? _getMeetLink(String message) {
    final match = RegExp(r'https://meet\.google\.com/[a-zA-Z0-9-]+')
        .firstMatch(message);

    return match?.group(0);
  }

  // Open a shared meeting link.
  Future<void> _joinMeeting(String link) async {
    try {
      final url = Uri.parse(link);

      final success = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open meeting link.')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error opening meeting: $e')));
    }
  }

  @override
  void dispose() {
    _readSubscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.receiverName),
        actions: [
          IconButton(
            tooltip: 'Start Video Call',
            onPressed: _isStartingCall ? null : _startVideoCall,
            icon: _isStartingCall
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.video_call),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _chatService.getMessages(widget.receiverId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                if (messages.isEmpty) {
                  return const Center(child: Text('Start your conversation!'));
                }

                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index].data();

                    final isMe =
                        message['senderId'] == _chatService.currentUserId;

                    final isRead = message['isRead'] == true;
                    final isImage = message['type'] == 'image';

                    final messageText = (message['text'] ?? '').toString();

                    final meetLink = _getMeetLink(messageText);

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 280),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isImage)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  message['imageUrl'] ?? '',
                                  width: 220,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const Text('Could not load image'),
                                ),
                              )
                            else if (meetLink != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Video Call Invitation',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  SelectableText(
                                    meetLink,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton.icon(
                                    onPressed: () => _joinMeeting(meetLink),
                                    icon: const Icon(Icons.video_call),
                                    label: const Text('Join Google Meet'),
                                  ),
                                ],
                              )
                            else
                              Text(
                                messageText,
                                style: TextStyle(
                                  color: isMe ? Colors.white : Colors.black,
                                ),
                              ),
                            if (isMe) ...[
                              const SizedBox(height: 5),
                              Icon(
                                Icons.done_all,
                                size: 16,
                                color: isRead
                                    ? Colors.lightBlueAccent
                                    : Colors.white70,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _isSendingImage ? null : _pickAndSendImage,
                    icon: _isSendingImage
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.image),
                    tooltip: 'Send image',
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Write a message or paste Meet link...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
