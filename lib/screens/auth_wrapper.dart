import 'package:checklist/screens/home_screen.dart';
import 'package:checklist/screens/login_screen.dart';
import 'package:checklist/screens/setup_profile_screen.dart';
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
                body: Center(child: CircularProgressIndicator()));
          }

          if (snapshot.hasError) {
            return Scaffold(body: Center(child: Text('Erro: ${snapshot.error}')));
          }

          if (snapshot.hasData && snapshot.data!.exists) {
            return const HomeScreen();
          } else {
            return const SetupProfileScreen();
          }
        },
      );
    }
  }
}