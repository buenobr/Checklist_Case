// lib/screens/admin_dashboard_screen.dart

import 'package:checklist/screens/admin_management_screen.dart';
import 'package:checklist/screens/admin_reports_screen.dart';
import 'package:checklist/screens/admin_user_management_screen.dart';
import 'package:checklist/screens/vehicle_selection_screen.dart';
import 'package:checklist/widgets/custom_app_bar.dart';
import 'package:checklist/widgets/dashboard_card.dart';
import 'package:flutter/foundation.dart'; // Garanta que este import está aqui
import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> dashboardItems = [
      {
        'icon': Icons.checklist,
        'title': 'Realizar Checklist',
        'color': Colors.teal,
        'onTap': () => Navigator.push(context,
            MaterialPageRoute(builder: (context) => const VehicleSelectionScreen())),
      },
      {
        'icon': Icons.bar_chart,
        'title': 'Relatórios',
        'color': Colors.orange,
        'onTap': () => Navigator.push(context,
            MaterialPageRoute(builder: (context) => const AdminReportsScreen())),
      },
      {
        'icon': Icons.manage_accounts,
        'title': 'Gerenciar Usuários',
        'color': Colors.blue,
        'onTap': () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const AdminUserManagementScreen())),
      },
      {
        'icon': Icons.edit_document,
        'title': 'Editar Veículos e Itens',
        'color': Colors.purple,
        'onTap': () => Navigator.push(context,
            MaterialPageRoute(builder: (context) => const AdminManagementScreen())),
      },
    ];

    // --- LÓGICA DE LAYOUT RESPONSIVO ---
    final SliverGridDelegate gridDelegate = kIsWeb
        ? const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 350,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            childAspectRatio: 1.2,
          )
        : const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          );

    return Scaffold(
      appBar:
          const CustomAppBar(title: 'Painel do Administrador', isAdmin: true),
      body: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: gridDelegate, // <-- A MÁGICA ACONTECE AQUI
        itemCount: dashboardItems.length,
        itemBuilder: (context, index) {
          final item = dashboardItems[index];
          return DashboardCard(
            icon: item['icon'],
            title: item['title'],
            color: item['color'],
            onTap: item['onTap'],
          );
        },
      ),
    );
  }
}