import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SubmissionDetailScreen extends StatelessWidget {
  final Map<String, dynamic> submissionData;
  final String? submissionId;

  const SubmissionDetailScreen({
    super.key,
    required this.submissionData,
    this.submissionId,
  });

  Future<void> _markAsResolved(BuildContext context) async {
    if (submissionId == null) return;

    await FirebaseFirestore.instance
        .collection('checklistSubmissions')
        .doc(submissionId)
        .update({'isReviewed': true});

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Problema marcado como resolvido!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final submissionDate = (submissionData['submissionDate'] as Timestamp).toDate();
    final formatter = DateFormat('dd/MM/yyyy \'às\' HH:mm');
    final items = (submissionData['items'] as Map<String, dynamic>).entries.toList();

    final bool hasUnresolvedProblems = submissionId != null &&
        (submissionData['hasProblems'] ?? false) &&
        !(submissionData['isReviewed'] ?? true);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Checklist'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Veículo: ${submissionData['vehicleName'] ?? 'N/A'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Matrícula: ${submissionData['vehicleLicensePlate'] ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Data: ${formatter.format(submissionDate)}', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  // --- LINHA ADICIONADA AQUI ---
                  Text('Realizado por: ${submissionData['userDisplayName'] ?? 'Desconhecido'}', style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Itens Verificados', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(),
          ...items.map((item) {
            final itemName = item.key;
            final itemDetails = item.value as Map<String, dynamic>;
            final status = itemDetails['status'] ?? 'N/A';
            final notes = itemDetails['notes'] ?? '';

            IconData statusIcon;
            Color statusColor;
            String statusText;

            switch (status) {
              case 'ok':
                statusIcon = Icons.check_circle;
                statusColor = Colors.green;
                statusText = 'OK';
                break;
              case 'problema':
                statusIcon = Icons.cancel;
                statusColor = Colors.red;
                statusText = 'Problema';
                break;
              default:
                statusIcon = Icons.info;
                statusColor = Colors.grey;
                statusText = 'Info';
            }

            if (itemName == 'Observações Finais') return const SizedBox.shrink();

            return ListTile(
              leading: Icon(statusIcon, color: statusColor),
              title: Text(itemName),
              subtitle: notes.isNotEmpty ? Text('Obs: $notes') : null,
              trailing: Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
            );
          }).toList(),
          
          if (submissionData['items'].containsKey('Observações Finais')) ...[
            const SizedBox(height: 24),
            const Text('Observações Finais', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                submissionData['items']['Observações Finais']['notes'],
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ]
        ],
      ),
      floatingActionButton: hasUnresolvedProblems
          ? FloatingActionButton.extended(
              onPressed: () => _markAsResolved(context),
              label: const Text('Marcar como Resolvido'),
              icon: const Icon(Icons.check),
              backgroundColor: Colors.green,
            )
          : null,
    );
  }
}