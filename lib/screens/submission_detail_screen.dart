import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SubmissionDetailScreen extends StatelessWidget {
  final Map<String, dynamic> submissionData;

  const SubmissionDetailScreen({super.key, required this.submissionData});

  @override
  Widget build(BuildContext context) {
    final submissionDate = (submissionData['submissionDate'] as Timestamp).toDate();
    final formatter = DateFormat('dd/MM/yyyy \'às\' HH:mm');
    final items = (submissionData['items'] as Map<String, dynamic>).entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Detalhes do Checklist'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Informações gerais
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Itens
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

            // Não mostrar as "Observações Finais" como um item normal
            if (itemName == 'Observações Finais') return const SizedBox.shrink();

            return ListTile(
              leading: Icon(statusIcon, color: statusColor),
              title: Text(itemName),
              subtitle: notes.isNotEmpty ? Text('Obs: $notes') : null,
              trailing: Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
            );
          }).toList(),
          
          // Observações Finais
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
    );
  }
}