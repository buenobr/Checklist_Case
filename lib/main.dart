// lib/main.dart

import 'package:checklist/core/app_theme.dart';
import 'package:checklist/screens/auth_wrapper.dart';
import 'package:checklist/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        StreamProvider<User?>(
          create: (context) => context.read<AuthService>().authStateChanges,
          initialData: null,
        ),
      ],
      child: MaterialApp(
        title: 'Checklist de Veículos',
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        // A mágica acontece aqui!
        home: LayoutBuilder(
          builder: (context, constraints) {
            // Define a largura máxima para a visualização "mobile"
            const mobileWidth = 450.0;

            // Se a tela for maior que a largura definida...
            if (constraints.maxWidth > mobileWidth) {
              // ...centraliza o conteúdo em um container com a largura máxima
              return Scaffold(
                backgroundColor: Colors.grey[200], // Um fundo para a "área de trabalho"
                body: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: mobileWidth,
                    ),
                    child: const AuthWrapper(),
                  ),
                ),
              );
            }

            // Se for uma tela de celular, exibe o app normalmente
            return const AuthWrapper();
          },
        ),
      ),
    );
  }
}