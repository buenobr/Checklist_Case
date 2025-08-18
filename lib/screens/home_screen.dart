import 'package:checklist/models/user_model.dart';
import 'package:checklist/screens/admin_dashboard_screen.dart';
import 'package:checklist/screens/user_dashboard_screen.dart';
import 'package:checklist/services/auth_service.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  late Future<UserModel?> _userDataFuture;

  @override
  void initState() {
    super.initState();
    // Inicia a busca pelos dados do usuário assim que a tela é criada
    _userDataFuture = _authService.getUserData();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _userDataFuture,
      builder: (context, snapshot) {
        // Enquanto está carregando, mostra um indicador de progresso
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Se deu erro ou não encontrou o usuário no Firestore
        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Não foi possível carregar os dados do usuário.'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => _authService.signOut(),
                    child: const Text('Fazer Logout'),
                  )
                ],
              ),
            ),
          );
        }

        // Se deu tudo certo, verifica o cargo (role)
        final user = snapshot.data!;

        if (user.role == 'admin') {
          // Se for admin, mostra o painel de admin
          return const AdminDashboardScreen();
        } else {
          // Senão, mostra o painel de usuário
          return const UserDashboardScreen();
        }
      },
    );
  }
}