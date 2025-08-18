import 'package:cloud_firestore/cloud_firestore.dart';

class Vehicle {
  final String id;
  final String name;
  final String licensePlate;

  Vehicle({
    required this.id,
    required this.name,
    required this.licensePlate,
  });

  factory Vehicle.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Vehicle(
      id: doc.id,
      name: data['name'] ?? 'Nome Indisponível',
      licensePlate: data['licensePlate'] ?? 'Placa Indisponível',
    );
  }
}