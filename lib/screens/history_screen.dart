import 'package:checklist/screens/submission_detail_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:checklist/widgets/custom_app_bar.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final DateFormat formatter = DateFormat('dd/MM/yyyy \'às\' HH:mm');

    return Scaffold(
      appBar: const CustomAppBar(title: 'Meu Histórico'),
      body: StreamBuilder<QuerySnapshot>(
        // A consulta busca na coleção 'checklistSubmissions'
        // e filtra para mostrar apenas os checklists do utilizador atual.
        stream: FirebaseFirestore.instance
            .collection('checklistSubmissions')
            .where('userId', isEqualTo: currentUser?.uid)
            .orderBy('submissionDate', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Ainda não submeteste nenhum checklist.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final submissions = snapshot.data!.docs;

          return ListView.builder(
            itemCount: submissions.length,
            itemBuilder: (context, index) {
              final submissionData = submissions[index].data() as Map<String, dynamic>;
              final submissionDate = (submissionData['submissionDate'] as Timestamp).toDate();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.receipt_long, size: 40),
                  title: Text(
                    submissionData['vehicleName'] ?? 'Veículo desconhecido',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(formatter.format(submissionDate)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Navega para o ecrã de detalhes ao tocar
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SubmissionDetailScreen(
                          submissionData: submissionData,
                        ),
                      ),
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