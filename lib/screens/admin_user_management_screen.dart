import 'package:checklist/screens/auth_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminUserManagementScreen extends StatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  State<AdminUserManagementScreen> createState() =>
      _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends State<AdminUserManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase().trim();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _updateUserRole(String uid, String newRole) async {
    final String action = newRole == 'admin' ? 'promover' : 'rebaixar';
    final bool? confirm = await _showConfirmationDialog(
      title: 'Confirmar Ação',
      content: 'Tem certeza que deseja $action este usuário?',
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'role': newRole});
    }
  }

  Future<void> _editDisplayName(String uid, String currentDisplayName) async {
    final TextEditingController nameController =
        TextEditingController(text: currentDisplayName);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Apelido'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Novo apelido'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(nameController.text.trim());
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'displayName': newName});
    }
  }

  Future<void> _deleteUser(String uid) async {
    final bool? confirm = await _showConfirmationDialog(
      title: 'Excluir Usuário',
      content:
          'Atenção! Esta ação é irreversível e irá apagar o registo do usuário no Firestore. A conta na autenticação do Firebase precisará ser removida manually.',
      confirmText: 'Excluir',
      isDestructive: true,
    );
    if (confirm == true) {
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
      await FirebaseAuth.instance.signOut();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthWrapper()),
        (route) => false,
      );
    }
  }

  Future<void> _approveUser(String uid) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({'status': 'approved'});
  }

  Future<void> _rejectUser(String uid) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).delete();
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
        title: const Text('Gerenciar Usuários'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar por e-mail ou nome',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Nenhum usuário encontrado.'));
                }

                var users = snapshot.data!.docs;

                if (_searchQuery.isNotEmpty) {
                  users = users.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final email =
                        (data['email'] ?? '').toString().toLowerCase();
                    final displayName =
                        (data['displayName'] ?? '').toString().toLowerCase();
                    return email.contains(_searchQuery) ||
                        displayName.contains(_searchQuery);
                  }).toList();
                }

                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final userDoc = users[index];
                    final userData = userDoc.data() as Map<String, dynamic>;
                    final String displayName =
                        userData['displayName'] ?? 'Nome não disponível';
                    final String email =
                        userData['email'] ?? 'E-mail não encontrado';
                    final String role = userData['role'] ?? 'user';
                    final String uid = userDoc.id;
                    final String? photoURL = userData['photoURL'];
                    final String status = userData['status'] ?? 'pending';

                    if (uid == FirebaseAuth.instance.currentUser?.uid) {
                      return const SizedBox.shrink();
                    }

                    return Card(
                      color: status == 'pending' ? Colors.orange.shade50 : null,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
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
                        subtitle: Text(status == 'pending'
                            ? 'Pendente de Aprovação'
                            : email),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'approve') _approveUser(uid);
                            if (value == 'reject_pending') _rejectUser(uid);
                            if (value == 'edit_name') {
                              _editDisplayName(uid, displayName);
                            }
                            if (value == 'promote') _updateUserRole(uid, 'admin');
                            if (value == 'demote') _updateUserRole(uid, 'user');
                            if (value == 'delete') _deleteUser(uid);
                          },
                          itemBuilder: (context) {
                            if (status == 'pending') {
                              return [
                                const PopupMenuItem(
                                  value: 'approve',
                                  child: Text('Aprovar Utilizador'),
                                ),
                                const PopupMenuItem(
                                  value: 'reject_pending',
                                  child: Text('Rejeitar',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ];
                            } else {
                              return [
                                const PopupMenuItem(
                                  value: 'edit_name',
                                  child: Text('Editar Apelido'),
                                ),
                                const PopupMenuDivider(),
                                if (role == 'user')
                                  const PopupMenuItem(
                                    value: 'promote',
                                    child: Text('Promover a Admin'),
                                  ),
                                if (role == 'admin')
                                  const PopupMenuItem(
                                    value: 'demote',
                                    child: Text('Rebaixar a Usuário'),
                                  ),
                                const PopupMenuDivider(),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Excluir',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ];
                            }
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}