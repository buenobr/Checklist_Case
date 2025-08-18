import 'package:checklist/screens/home_screen.dart';
import 'package:checklist/screens/login_screen.dart';
import 'package:checklist/screens/setup_profile_screen.dart';
import 'package:checklist/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseUser = Provider.of<User?>(context);
    final authService = Provider.of<AuthService>(context, listen: false);

    if (firebaseUser != null) {
      // Utilizador está logado, agora verifica se o perfil no Firestore existe.
      return FutureBuilder<bool>(
        future: authService.doesUserExistInFirestore(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          
          if (snapshot.hasData && snapshot.data == true) {
            // Se o perfil existe, vai para o ecrã principal.
            return const HomeScreen();
          } else {
            // Se o perfil NÃO existe, é um novo utilizador. Vai para o ecrã de configuração.
            return const SetupProfileScreen();
          }
        },
      );
    } else {
      // Utilizador não está logado, vai para o ecrã de login.
      return const LoginScreen();
    }
  }
}