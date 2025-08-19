import 'package:checklist/screens/admin_notifications_screen.dart'; // NOVO IMPORT
import 'package:checklist/screens/auth_wrapper.dart';
import 'package:checklist/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // NOVO IMPORT
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:checklist/screens/history_screen.dart';
import 'package:provider/provider.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final PreferredSizeWidget? bottom;
  final bool isAdmin; // NOVO CAMPO: para saber se o usuário é admin

  const CustomAppBar({
    super.key,
    required this.title,
    this.bottom,
    this.isAdmin = false, // Valor padrão é falso
  });

  @override
  Widget build(BuildContext context) {
    final AuthService authService = Provider.of<AuthService>(context, listen: false);
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return AppBar(
      title: Text(title),
      bottom: bottom,
      actions: [
        // --- LÓGICA DO ÍCONE DE SINO AQUI ---
        if (isAdmin)
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('checklistSubmissions')
                .where('hasProblems', isEqualTo: true)
                .where('isReviewed', isEqualTo: false)
                .snapshots(),
            builder: (context, snapshot) {
              final newNotificationsCount = snapshot.data?.docs.length ?? 0;

              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AdminNotificationsScreen()),
                      );
                    },
                    tooltip: 'Notificações',
                  ),
                  if (newNotificationsCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          '$newNotificationsCount',
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        if (currentUser != null)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'logout') {
                  authService.signOut();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const AuthWrapper()),
                    (route) => false,
                  );
                }
                if (value == 'history') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HistoryScreen()),
                  );
                }
                if (value == 'home') {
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
            ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));
}