import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  static DocumentReference<Map<String, dynamic>> document(String uid) => FirebaseFirestore.instance.collection('users').doc(uid);
  static Future<void> createIfMissing(User user, String name) async {
    final ref = document(user.uid);
    final snapshot = await ref.get();
    if (!snapshot.exists) {
      await ref.set({'name': name, 'email': user.email ?? '', 'photoUrl': '', 'createdAt': FieldValue.serverTimestamp()});
    }
  }
}
