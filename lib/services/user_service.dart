import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> getUsers() {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw Exception('Please login first.');
    }

    return _firestore.collection('publicProfiles').snapshots().map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.id != currentUser.uid)
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    });
  }
}
