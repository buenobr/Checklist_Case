import 'package:checklist/models/user_model.dart';
import 'package:checklist/screens/admin_dashboard_screen.dart';
import 'package:checklist/screens/login_screen.dart';
import 'package:checklist/screens/pending_approval_screen.dart';
import 'package:checklist/screens/setup_profile_screen.dart';
import 'package:checklist/screens/user_dashboard_screen.dart';
import 'package:checklist/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseUser = Provider.of<User?>(context);
    
    if (firebaseUser == null) {
      return const LoginScreen();
    } else {
      return StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(firebaseUser.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const SetupProfileScreen();
          }

          final userModel = UserModel.fromFirestore(snapshot.data!);

          switch (userModel.status) {
            case 'approved':
              if (userModel.role == 'admin') {
                return const AdminDashboardScreen();
              } else {
                return const UserDashboardScreen();
              }
            case 'pending':
              return const PendingApprovalScreen();
            default:
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Provider.of<AuthService>(context, listen: false).signOut();
              });
              return const LoginScreen();
          }
        },
      );
    }
  }
}