import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminRejectedUsersScreen extends StatefulWidget {
  const AdminRejectedUsersScreen({super.key});

  @override
  State<AdminRejectedUsersScreen> createState() =>
      _AdminRejectedUsersScreenState();
}

class _AdminRejectedUsersScreenState extends State<AdminRejectedUsersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _reInstateUser(String uid) async {
    final bool? confirm = await _showConfirmationDialog(
      title: 'Reativar Utilizador',
      content:
          'Tem a certeza de que deseja reativar este utilizador? O seu status será alterado para "pendente" e ele voltará para a lista de aprovação.',
    );
    if (confirm == true) {
      await _firestore
          .collection('users')
          .doc(uid)
          .update({'status': 'pending'});
    }
  }

  Future<void> _permanentlyDeleteUser(String uid) async {
    final bool? confirm = await _showConfirmationDialog(
      title: 'Excluir Permanentemente',
      content:
          'Atenção! Esta ação é irreversível e irá apagar permanentemente o registo deste utilizador do banco de dados.',
      confirmText: 'Excluir Permanentemente',
      isDestructive: true,
    );
    if (confirm == true) {
      await _firestore.collection('users').doc(uid).delete();
    }
  }

  Future<bool?> _showConfirmationDialog({
    required String title,
    required String content,
    String confirmText = 'Confirmar',
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              confirmText,
              style: TextStyle(
                  color: isDestructive
                      ? Colors.red
                      : Theme.of(context).primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Utilizadores Rejeitados'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('users')
            .where('status', isEqualTo: 'rejected')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum utilizador rejeitado encontrado.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final userDoc = users[index];
              final userData = userDoc.data() as Map<String, dynamic>;
              final String displayName =
                  userData['displayName'] ?? 'Nome não disponível';
              final String email = userData['email'] ?? 'E-mail não encontrado';
              final String uid = userDoc.id;
              final String? photoURL = userData['photoURL'];

              return Card(
                color: Colors.red.shade50,
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        photoURL != null ? NetworkImage(photoURL) : null,
                    child: photoURL == null
                        ? Text(displayName.isNotEmpty
                            ? displayName.substring(0, 1).toUpperCase()
                            : '?')
                        : null,
                  ),
                  title: Text(displayName),
                  subtitle: Text(email),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'reinstate') {
                        _reInstateUser(uid);
                      }
                      if (value == 'delete_permanently') {
                        _permanentlyDeleteUser(uid);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'reinstate',
                        child: Text('Reativar (Mover para Pendentes)'),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'delete_permanently',
                        child: Text('Excluir Permanentemente',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}