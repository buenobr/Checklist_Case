import 'package:checklist/models/vehicle_model.dart';
import 'package:checklist/screens/checklist_screen.dart';
import 'package:checklist/widgets/custom_app_bar.dart'; // IMPORT ALTERADO
import 'package:checklist/widgets/dashboard_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class VehicleSelectionScreen extends StatelessWidget {
  const VehicleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // USO DO NOVO WIDGET AQUI
      appBar: const CustomAppBar(title: 'Escolha um Veículo'),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('vehicles')
            .where('isActive', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Nenhum veículo disponível no momento.'),
            );
          }

          final vehicles = snapshot.data!.docs
              .map((doc) => Vehicle.fromFirestore(doc))
              .toList();

          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];
              return DashboardCard(
                icon: Icons.directions_car,
                title: vehicle.name,
                color: Colors.blueGrey,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChecklistScreen(vehicle: vehicle),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}