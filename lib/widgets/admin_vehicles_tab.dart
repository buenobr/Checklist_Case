import 'package:checklist/models/vehicle_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminVehiclesTab extends StatelessWidget {
  const AdminVehiclesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference vehiclesCollection = FirebaseFirestore.instance.collection('vehicles');

    Future<void> _showVehicleDialog({Vehicle? vehicle}) async {
      final nameController = TextEditingController(text: vehicle?.name);
      final plateController = TextEditingController(text: vehicle?.licensePlate);
      final formKey = GlobalKey<FormState>();

      await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(vehicle == null ? 'Adicionar Veículo' : 'Editar Veículo'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nome do Veículo'),
                    validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
                  ),
                  TextFormField(
                    controller: plateController,
                    decoration: const InputDecoration(labelText: 'Matrícula'),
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
                    if (vehicle == null) {
                      await vehiclesCollection.add({
                        'name': nameController.text.trim(),
                        'licensePlate': plateController.text.trim(),
                        'isActive': true,
                        'createdAt': FieldValue.serverTimestamp(),
                      });
                    } else {
                      await vehiclesCollection.doc(vehicle.id).update({
                        'name': nameController.text.trim(),
                        'licensePlate': plateController.text.trim(),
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
        stream: vehiclesCollection.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final vehicles = snapshot.data!.docs.map((doc) => Vehicle.fromFirestore(doc)).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final v = vehicles[index];
              return Card(
                // **MARGEM AJUSTADA AQUI**
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  leading: const Icon(Icons.directions_car_filled, size: 40, color: Colors.blueGrey),
                  title: Text(v.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text(v.licensePlate, style: const TextStyle(fontSize: 14)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blueGrey), onPressed: () => _showVehicleDialog(vehicle: v)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          // Adicionar confirmação antes de apagar
                          final confirm = await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Confirmar Exclusão'),
                              content: Text('Tem a certeza de que quer excluir o veículo "${v.name}"?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
                                TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Excluir', style: TextStyle(color: Colors.red))),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await vehiclesCollection.doc(v.id).delete();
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
        onPressed: () => _showVehicleDialog(),
        child: const Icon(Icons.add),
        tooltip: 'Adicionar Veículo',
      ),
    );
  }
}