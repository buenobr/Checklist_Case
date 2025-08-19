import 'package:checklist/models/vehicle_model.dart';
import 'package:checklist/screens/checklist_screen.dart';
import 'package:checklist/widgets/custom_app_bar.dart';
import 'package:checklist/widgets/dashboard_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // IMPORT NECESSÁRIO PARA VERIFICAR A PLATAFORMA (kIsWeb)
import 'package:flutter/material.dart';

class VehicleSelectionScreen extends StatelessWidget {
  const VehicleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          
          // --- LÓGICA DE LAYOUT RESPONSIVO AQUI ---
          final SliverGridDelegate gridDelegate = kIsWeb
              ? const SliverGridDelegateWithMaxCrossAxisExtent( // Layout para WEB
                  maxCrossAxisExtent: 350,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 20,
                  childAspectRatio: 1.2,
                )
              : const SliverGridDelegateWithFixedCrossAxisCount( // Layout para MOBILE
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                );

          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: gridDelegate, // Usa a grade definida acima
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