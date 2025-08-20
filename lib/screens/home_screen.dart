import 'package:checklist/models/user_model.dart';
import 'package:checklist/screens/admin_dashboard_screen.dart';
import 'package:checklist/screens/pending_approval_screen.dart';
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
    _userDataFuture = _authService.getUserData();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _userDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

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

        final user = snapshot.data!;

        if (user.status == 'pending') {
          return const PendingApprovalScreen();
        }

        if (user.status == 'approved') {
          if (user.role == 'admin') {
            return const AdminDashboardScreen();
          } else {
            return const UserDashboardScreen();
          }
        }

        return const PendingApprovalScreen();
      },
    );
  }
}