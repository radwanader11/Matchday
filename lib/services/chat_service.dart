import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Backend URL
  static const String _backendUrl = 'http://localhost:3000';

  String get currentUserId {
    final user = _auth.currentUser;
    if (user == null) throw Exception('You must login first.');
    return user.uid;
  }

  String _getChatId(String user1, String user2) {
    final ids = [user1, user2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Future<DocumentReference<Map<String, dynamic>>> _prepareChat(
    String receiverId,
    String lastMessage,
  ) async {
    final sender = _auth.currentUser;
    if (sender == null) throw Exception('You must login first.');

    if (sender.uid == receiverId) {
      throw Exception('You cannot chat with yourself.');
    }

    final chatId = _getChatId(sender.uid, receiverId);
    final chatRef = _firestore.collection('chats').doc(chatId);

    await chatRef.set({
      'participants': [sender.uid, receiverId]..sort(),
      'lastMessage': lastMessage,
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return chatRef;
  }

  // Send push notification through the Node.js backend.
  // Notification errors must not affect the sent chat message.
  Future<void> _sendNotification({
    required String chatId,
    required String receiverId,
    required String message,
  }) async {
    try {
      final sender = _auth.currentUser;
      if (sender == null) return;

      final idToken = await sender.getIdToken();
      if (idToken == null) {
        debugPrint('Notification skipped: Firebase ID token is unavailable.');
        return;
      }

      final response = await http
          .post(
            Uri.parse('$_backendUrl/api/notifications/chat'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({
              'chatId': chatId,
              'receiverId': receiverId,
              'message': message,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('Chat notification request sent successfully.');
      } else {
        debugPrint(
          'Chat notification failed: '
          '${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Chat notification error: $e');
    }
  }

  Future<void> sendMessage({
    required String receiverId,
    required String text,
  }) async {
    final message = text.trim();
    if (message.isEmpty) return;

    final sender = _auth.currentUser;
    if (sender == null) throw Exception('You must login first.');

    final chatId = _getChatId(sender.uid, receiverId);
    final chatRef = await _prepareChat(receiverId, message);

    // Save the message first.
    await chatRef.collection('messages').add({
      'senderId': sender.uid,
      'receiverId': receiverId,
      'text': message,
      'type': 'text',
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // Notify the receiver after the message is saved.
    await _sendNotification(
      chatId: chatId,
      receiverId: receiverId,
      message: message,
    );
  }

  Future<void> sendImage({
    required String receiverId,
    required XFile image,
  }) async {
    final sender = _auth.currentUser;
    if (sender == null) throw Exception('You must login first.');

    final chatId = _getChatId(sender.uid, receiverId);
    final chatRef = await _prepareChat(receiverId, '📷 Image');

    final bytes = await image.readAsBytes();
    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}_${sender.uid}.jpg';

    final imageRef = _storage.ref().child('chat_media/$chatId/$fileName');

    await imageRef.putData(
      bytes,
      SettableMetadata(contentType: image.mimeType ?? 'image/jpeg'),
    );

    final imageUrl = await imageRef.getDownloadURL();

    // Save the image message first.
    await chatRef.collection('messages').add({
      'senderId': sender.uid,
      'receiverId': receiverId,
      'text': '',
      'type': 'image',
      'imageUrl': imageUrl,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // Notify the receiver after the image message is saved.
    await _sendNotification(
      chatId: chatId,
      receiverId: receiverId,
      message: '📷 Image',
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String receiverId) {
    final chatId = _getChatId(currentUserId, receiverId);

    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> markMessagesAsRead(String senderId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('You must login first.');

    final chatId = _getChatId(currentUser.uid, senderId);

    final messagesRef = _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages');

    final unreadMessages = await messagesRef
        .where('receiverId', isEqualTo: currentUser.uid)
        .where('senderId', isEqualTo: senderId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();

    for (final doc in unreadMessages.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    if (unreadMessages.docs.isNotEmpty) {
      await batch.commit();
    }
  }
}
