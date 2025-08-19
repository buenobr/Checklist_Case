import 'package:checklist/models/checklist_item_model.dart';
import 'package:checklist/models/vehicle_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChecklistScreen extends StatefulWidget {
  final Vehicle vehicle;
  const ChecklistScreen({super.key, required this.vehicle});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  List<ChecklistItem> _items = [];
  bool _isLoading = true;
  int _currentItemIndex = 0;
  // Mapa para guardar as respostas localmente
  final Map<String, Map<String, String>> _responses = {};
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadChecklistItems();
  }

  Future<void> _loadChecklistItems() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('checklistItems')
          .where('isActive', isEqualTo: true)
          .orderBy('order')
          .get();
      if (mounted) {
        setState(() {
          _items = snapshot.docs.map((doc) => ChecklistItem.fromFirestore(doc)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _answerQuestion(String status) {
    final currentItem = _items[_currentItemIndex];
    
    if (status == 'problema') {
      _showProblemConfirmationDialog(currentItem);
    } else {
      _responses[currentItem.name] = {'status': status, 'notes': ''};
      _goToNextItem();
    }
  }

  Future<void> _showProblemConfirmationDialog(ChecklistItem item) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Comentário?'),
        content: Text('O item "${item.name}" foi marcado com um problema. Deseja adicionar uma descrição?'),
        actions: [
          TextButton(
            onPressed: () {
              _responses[item.name] = {'status': 'problema', 'notes': ''};
              Navigator.of(context).pop();
              _goToNextItem();
            },
            child: const Text('Não'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showProblemNotesDialog(item);
            },
            child: const Text('Sim'),
          ),
        ],
      ),
    );
  }

  void _goToNextItem() {
    if (mounted) {
      setState(() {
        if (_currentItemIndex < _items.length - 1) {
          _currentItemIndex++;
        }
      });
    }
  }

  Future<void> _showProblemNotesDialog(ChecklistItem item) async {
    final TextEditingController problemController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Problema em: ${item.name}'),
        content: TextField(
          controller: problemController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Descreva o problema (opcional)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _responses[item.name] = {
                'status': 'problema',
                'notes': problemController.text.trim(),
              };
              Navigator.of(context).pop();
              _goToNextItem();
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  // --- FUNÇÃO CORRIGIDA AQUI ---
  Future<void> _submitChecklist() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      String userDisplayName = user.displayName ?? user.phoneNumber ?? user.email ?? 'Desconhecido';
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        userDisplayName = (userDoc.data() as Map<String, dynamic>)['displayName'] ?? userDisplayName;
      }

      if (_notesController.text.trim().isNotEmpty) {
         _responses['Observações Finais'] = {
           'status': 'info',
           'notes': _notesController.text.trim(),
         };
      }

      bool hasProblems = _responses.values.any((response) => response['status'] == 'problema');

      // Prepara os dados para o Firestore de forma organizada
      final Map<String, dynamic> submissionData = {
        'submissionDate': FieldValue.serverTimestamp(),
        'userId': user.uid,
        'userDisplayName': userDisplayName,
        'vehicleId': widget.vehicle.id,
        'vehicleName': widget.vehicle.name,
        'vehicleLicensePlate': widget.vehicle.licensePlate,
        'items': _responses,
        'hasProblems': hasProblems,
      };

      // Adiciona o campo 'isReviewed' apenas se houver problemas
      if (hasProblems) {
        submissionData['isReviewed'] = false;
      }

      await FirebaseFirestore.instance.collection('checklistSubmissions').add(submissionData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Checklist enviado com sucesso!'), backgroundColor: Colors.green),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao enviar: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildChecklistCard(ChecklistItem item) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            item.category.toUpperCase(),
            style: TextStyle(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            item.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryScreen() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.task_alt, color: Colors.green, size: 100),
            const SizedBox(height: 24),
            const Text(
              'Checklist Concluído!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Adicione uma observação final se necessário e clique em enviar.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Observações Finais',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.send),
              label: const Text('Enviar Checklist'),
              onPressed: _submitChecklist,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFinished = _items.isNotEmpty && _currentItemIndex >= _items.length - 1 && _responses.length >= _items.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Checklist: ${widget.vehicle.name}'),
        actions: [
          if (!isFinished && _items.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Text(
                  '${_currentItemIndex + 1 > _items.length ? _items.length : _currentItemIndex + 1}/${_items.length}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('Nenhum item de checklist configurado.'))
              : Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                        child: isFinished
                            ? _buildSummaryScreen()
                            : _buildChecklistCard(_items[_currentItemIndex]),
                      ),
                    ),
                    if (!isFinished)
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _answerQuestion('problema'),
                              icon: const Icon(Icons.close),
                              label: const Text('Problema'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade700,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _answerQuestion('ok'),
                              icon: const Icon(Icons.check),
                              label: const Text('OK'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade700,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                      )
                  ],
                ),
    );
  }
}