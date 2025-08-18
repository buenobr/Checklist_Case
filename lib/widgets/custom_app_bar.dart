import 'package:checklist/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:checklist/screens/history_screen.dart'; // NOVO IMPORT

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key, 
    required this.title,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return AppBar(
      title: Text(title),
      bottom: bottom,
      actions: [
        if (currentUser != null)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'logout') {
                  authService.signOut();
                }
                // **LÓGICA DE NAVEGAÇÃO ADICIONADA AQUI**
                if (value == 'history') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HistoryScreen()),
                  );
                }
                if (value == 'home') {
                  // Volta para o ecrã inicial (AuthWrapper)
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'home',
                  child: ListTile(
                    leading: Icon(Icons.home),
                    title: Text('Tela Inicial'),
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'history',
                  child: ListTile(
                    leading: Icon(Icons.history),
                    title: Text('Histórico'),
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: ListTile(
                    leading: Icon(Icons.exit_to_app),
                    title: Text('Deslogar'),
                  ),
                ),
              ],
              child: const Icon(
                Icons.more_vert,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));
}