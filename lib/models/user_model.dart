import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String role;
  final String displayName;
  final String? photoURL;
  final String status;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.displayName,
    this.photoURL,
    required this.status,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
      displayName: data['displayName'] ?? '',
      photoURL: data['photoURL'],
      status: data['status'] ?? 'pending',
    );
  }
}