import 'package:cloud_firestore/cloud_firestore.dart';

class ChecklistItem {
  final String id;
  final String name;
  final String category;

  ChecklistItem({
    required this.id,
    required this.name,
    required this.category,
  });

  factory ChecklistItem.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ChecklistItem(
      id: doc.id,
      name: data['itemName'] ?? 'Item Desconhecido',
      category: data['category'] ?? 'Geral',
    );
  }
}