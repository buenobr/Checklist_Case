import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:checklist/screens/login_screen.dart';
import 'package:checklist/screens/home_screen.dart'; // Criaremos em breve

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseUser = context.watch<User?>();

    if (firebaseUser != null) {
      return const HomeScreen(); // Se logado, vai pra Home
    }
    return const LoginScreen(); // Senão, vai pro Login
  }
}