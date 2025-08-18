import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DatabaseSeederService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Função principal que chama as outras
  Future<void> seedDatabase() async {
    debugPrint('Iniciando população do banco de dados...');
    await _seedChecklistItems();
    await _seedVehicles();
    debugPrint('População do banco de dados concluída!');
  }

  // Popula os itens do checklist
  Future<void> _seedChecklistItems() async {
    final CollectionReference itemsRef = _firestore.collection('checklistItems');

    // VERIFICA se a coleção já tem dados para não duplicar
    final snapshot = await itemsRef.limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      debugPrint('Coleção "checklistItems" já populada. Ignorando.');
      return;
    }

    debugPrint('Populando "checklistItems"...');
    final List<Map<String, dynamic>> items = [
      {'itemName': 'Buzina', 'category': 'Segurança', 'order': 1, 'isActive': true},
      {'itemName': 'Cinto de segurança', 'category': 'Segurança', 'order': 2, 'isActive': true},
      {'itemName': 'Quebra sol', 'category': 'Conforto', 'order': 3, 'isActive': true},
      {'itemName': 'Retrovisor interno', 'category': 'Segurança', 'order': 4, 'isActive': true},
      {'itemName': 'Retrovisor direito/esquerdo', 'category': 'Segurança', 'order': 5, 'isActive': true},
      {'itemName': 'Limpador de para-brisa', 'category': 'Segurança', 'order': 6, 'isActive': true},
      {'itemName': 'Limpeza interna', 'category': 'Aparência', 'order': 7, 'isActive': true},
      {'itemName': 'Farol baixo', 'category': 'Iluminação', 'order': 8, 'isActive': true},
      {'itemName': 'Farol alto', 'category': 'Iluminação', 'order': 9, 'isActive': true},
      {'itemName': 'Meia luz', 'category': 'Iluminação', 'order': 10, 'isActive': true},
      {'itemName': 'Luz de freio', 'category': 'Iluminação', 'order': 11, 'isActive': true},
      {'itemName': 'Luz de ré', 'category': 'Iluminação', 'order': 12, 'isActive': true},
      {'itemName': 'Luz de placa', 'category': 'Iluminação', 'order': 13, 'isActive': true},
      {'itemName': 'Luzes do painel', 'category': 'Iluminação', 'order': 14, 'isActive': true},
      {'itemName': 'Seta direita/esquerda', 'category': 'Iluminação', 'order': 15, 'isActive': true},
      {'itemName': 'Pisca alerta', 'category': 'Iluminação', 'order': 16, 'isActive': true},
      {'itemName': 'Luz interna', 'category': 'Iluminação', 'order': 17, 'isActive': true},
      {'itemName': 'Velocímetro / Tacógrafo', 'category': 'Instrumentos', 'order': 18, 'isActive': true},
      {'itemName': 'Freios', 'category': 'Mecânica', 'order': 19, 'isActive': true},
      {'itemName': 'Macaco', 'category': 'Ferramentas', 'order': 20, 'isActive': true},
      {'itemName': 'Chave de roda', 'category': 'Ferramentas', 'order': 21, 'isActive': true},
      {'itemName': 'Triângulo de sinalização', 'category': 'Ferramentas', 'order': 22, 'isActive': true},
      {'itemName': 'Extintor de incêndio', 'category': 'Segurança', 'order': 23, 'isActive': true},
      {'itemName': 'Portas - travas', 'category': 'Estrutura', 'order': 24, 'isActive': true},
      {'itemName': 'Limpeza externa', 'category': 'Aparência', 'order': 25, 'isActive': true},
      {'itemName': 'Fechamento das janelas', 'category': 'Estrutura', 'order': 26, 'isActive': true},
      {'itemName': 'Para-brisa', 'category': 'Estrutura', 'order': 27, 'isActive': true},
      {'itemName': 'Óleo do motor', 'category': 'Fluidos', 'order': 28, 'isActive': true},
      {'itemName': 'Nível água do radiador', 'category': 'Fluidos', 'order': 29, 'isActive': true},
      {'itemName': 'Fluido de freio', 'category': 'Fluidos', 'order': 30, 'isActive': true},
      {'itemName': 'Pneus (estado/calibragem)', 'category': 'Mecânica', 'order': 31, 'isActive': true},
      {'itemName': 'Pneu reserva (estepe)', 'category': 'Mecânica', 'order': 32, 'isActive': true},
      {'itemName': 'Bancos encostamento/assentos', 'category': 'Conforto', 'order': 33, 'isActive': true},
      {'itemName': 'Para-choque dianteiro', 'category': 'Estrutura', 'order': 34, 'isActive': true},
      {'itemName': 'Para-choque traseiro', 'category': 'Estrutura', 'order': 35, 'isActive': true},
      {'itemName': 'Lataria', 'category': 'Estrutura', 'order': 36, 'isActive': true},
    ];

    for (var item in items) {
      await itemsRef.add(item);
    }
  }

  // Popula os veículos iniciais
  Future<void> _seedVehicles() async {
    final CollectionReference vehiclesRef = _firestore.collection('vehicles');

    // VERIFICA se a coleção já tem dados para não duplicar
    final snapshot = await vehiclesRef.limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      debugPrint('Coleção "vehicles" já populada. Ignorando.');
      return;
    }

    debugPrint('Populando "vehicles"...');
    final List<Map<String, dynamic>> vehicles = [
      {'name': 'Fiat Uno', 'licensePlate': 'UNO1A11', 'isActive': true, 'createdAt': FieldValue.serverTimestamp()},
      {'name': 'Bongo KIA', 'licensePlate': 'KIA2B22', 'isActive': true, 'createdAt': FieldValue.serverTimestamp()},
      {'name': 'Mercedes 709', 'licensePlate': 'MER3C33', 'isActive': true, 'createdAt': FieldValue.serverTimestamp()},
      {'name': 'Sprinter', 'licensePlate': 'SPR4D44', 'isActive': true, 'createdAt': FieldValue.serverTimestamp()},
    ];

    for (var vehicle in vehicles) {
      await vehiclesRef.add(vehicle);
    }
  }
}