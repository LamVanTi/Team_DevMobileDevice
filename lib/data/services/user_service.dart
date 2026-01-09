import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final _users = FirebaseFirestore.instance.collection('users');

  Future<void> createUser(AppUser user) async {
    await _users.doc(user.uid).set(user.toMap());
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(uid, doc.data()!);
  }

  Future<void> updateRole(String uid, String role) async {
    await _users.doc(uid).update({'role': role});
  }
  Future<(AppUser, DateTime)> getUserWithCreatedAt(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) {
      throw Exception('User not found');
    }

    final data = doc.data()!;
    final appUser = AppUser.fromMap(uid, data);
    final createdAt = (data['createdAt'] as Timestamp).toDate();

    return (appUser, createdAt);
  }
}



