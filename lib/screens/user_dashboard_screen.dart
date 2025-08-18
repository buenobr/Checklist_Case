import 'package:checklist/models/user_model.dart';
import 'package:checklist/screens/vehicle_selection_screen.dart';
import 'package:checklist/services/auth_service.dart';
import 'package:checklist/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  final AuthService _authService = AuthService();
  late Future<UserModel?> _userDataFuture;

  @override
  void initState() {
    super.initState();
    // Inicia a busca pelos dados do utilizador assim que o ecrã é criado
    _userDataFuture = _authService.getUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Checklist de Veículos'),
      body: FutureBuilder<UserModel?>(
        future: _userDataFuture,
        builder: (context, snapshot) {
          // Enquanto está a carregar os dados, mostra um círculo de progresso
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Se deu erro ou não encontrou os dados
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('Não foi possível carregar os dados do utilizador.'),
            );
          }

          // Se encontrou os dados, usa o apelido!
          final user = snapshot.data!;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.checklist_rtl, size: 100, color: Colors.blueAccent),
                  const SizedBox(height: 24),
                  // **ALTERAÇÃO PRINCIPAL AQUI**
                  // Agora usa o `user.displayName` que veio do Firestore
                  Text(
                    'Bem-vindo, ${user.displayName}!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pronto para começar?',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 48),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const VehicleSelectionScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                    child: const Text('Iniciar Novo Checklist'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}