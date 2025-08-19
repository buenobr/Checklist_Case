import 'package:checklist/widgets/problem_preview_dialog.dart'; // NOVO IMPORT
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificações de Problemas'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('checklistSubmissions')
            .where('hasProblems', isEqualTo: true)
            .where('isReviewed', isEqualTo: false)
            .orderBy('submissionDate', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Nenhum problema novo a ser revisado.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ),
            );
          }

          final submissions = snapshot.data!.docs;
          final DateFormat formatter = DateFormat('dd/MM/yy \'às\' HH:mm');

          return ListView.builder(
            itemCount: submissions.length,
            itemBuilder: (context, index) {
              final doc = submissions[index];
              final data = doc.data() as Map<String, dynamic>;
              final date = (data['submissionDate'] as Timestamp).toDate();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Icon(Icons.warning_amber_rounded, color: Colors.amber.shade700),
                  title: Text(data['vehicleName'] ?? 'Veículo desconhecido'),
                  subtitle: Text(
                      'Por: ${data['userDisplayName'] ?? 'N/A'}\nEm: ${formatter.format(date)}'),
                  isThreeLine: true,
                  // --- MUDANÇA AQUI: Agora chama o diálogo de pré-visualização ---
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return ProblemPreviewDialog(
                          submissionData: data,
                          submissionId: doc.id,
                        );
                      },
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}