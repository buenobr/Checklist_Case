import 'package:checklist/models/checklist_item_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminChecklistItemsTab extends StatelessWidget {
  const AdminChecklistItemsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference itemsCollection = FirebaseFirestore.instance.collection('checklistItems');

    Future<void> _showItemDialog({ChecklistItem? item}) async {
      final nameController = TextEditingController(text: item?.name);
      final categoryController = TextEditingController(text: item?.category);
      final formKey = GlobalKey<FormState>();

      await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(item == null ? 'Adicionar Item' : 'Editar Item'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nome do Item'),
                    validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
                  ),
                  TextFormField(
                    controller: categoryController,
                    decoration: const InputDecoration(labelText: 'Categoria'),
                    validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    if (item == null) {
                      await itemsCollection.add({
                        'itemName': nameController.text.trim(),
                        'category': categoryController.text.trim(),
                        'isActive': true,
                        'order': await itemsCollection.get().then((snap) => snap.size + 1),
                      });
                    } else {
                      await itemsCollection.doc(item.id).update({
                        'itemName': nameController.text.trim(),
                        'category': categoryController.text.trim(),
                      });
                    }
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('Salvar'),
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: itemsCollection.orderBy('order').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final items = snapshot.data!.docs.map((doc) => ChecklistItem.fromFirestore(doc)).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final i = items[index];
              return Card(
                // **MARGEM AJUSTADA AQUI**
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  leading: const Icon(Icons.rule, size: 40, color: Colors.blueGrey),
                  title: Text(i.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text(i.category, style: const TextStyle(fontSize: 14)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blueGrey), onPressed: () => _showItemDialog(item: i)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                           // Adicionar confirmação antes de apagar
                          final confirm = await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Confirmar Exclusão'),
                              content: Text('Tem a certeza de que quer excluir o item "${i.name}"?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
                                TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Excluir', style: TextStyle(color: Colors.red))),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await itemsCollection.doc(i.id).delete();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showItemDialog(),
        child: const Icon(Icons.add),
        tooltip: 'Adicionar Item',
      ),
    );
  }
}