import 'package:checklist/screens/submission_detail_screen.dart';
import 'package:flutter/material.dart';

class ProblemPreviewDialog extends StatelessWidget {
  final Map<String, dynamic> submissionData;
  final String submissionId;

  const ProblemPreviewDialog({
    super.key,
    required this.submissionData,
    required this.submissionId,
  });

  @override
  Widget build(BuildContext context) {
    // Filtra para pegar apenas os itens com status "problema"
    final problemItems = (submissionData['items'] as Map<String, dynamic>).entries.where((item) {
      final details = item.value as Map<String, dynamic>;
      return details['status'] == 'problema';
    }).toList();

    return AlertDialog(
      title: const Text('Itens Não Conformes'),
      content: SizedBox(
        width: double.maxFinite,
        child: problemItems.isEmpty
            ? const Text('Nenhum item com problema encontrado neste checklist.')
            : ListView.builder(
                shrinkWrap: true,
                itemCount: problemItems.length,
                itemBuilder: (context, index) {
                  final item = problemItems[index];
                  final itemName = item.key;
                  final itemDetails = item.value as Map<String, dynamic>;
                  final notes = itemDetails['notes'] ?? 'Nenhuma observação.';
                  return ListTile(
                    leading: const Icon(Icons.cancel, color: Colors.red),
                    title: Text(itemName),
                    subtitle: Text(notes),
                  );
                },
              ),
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('Fechar'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        ElevatedButton(
          child: const Text('Ver Checklist Completo'),
          onPressed: () {
            Navigator.of(context).pop(); // Fecha o diálogo
            Navigator.push( // Abre a tela de detalhes
              context,
              MaterialPageRoute(
                builder: (context) => SubmissionDetailScreen(
                  submissionData: submissionData,
                  submissionId: submissionId,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}