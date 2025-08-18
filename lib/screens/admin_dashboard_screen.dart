import 'package:checklist/screens/admin_management_screen.dart';
import 'package:checklist/screens/admin_reports_screen.dart';
import 'package:checklist/screens/admin_user_management_screen.dart';
import 'package:checklist/screens/vehicle_selection_screen.dart';
import 'package:checklist/widgets/custom_app_bar.dart';
import 'package:checklist/widgets/dashboard_card.dart';
import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Para facilitar a construção do grid, criamos uma lista com os dados dos cards
    final List<Map<String, dynamic>> dashboardItems = [
      {
        'icon': Icons.checklist,
        'title': 'Realizar Checklist',
        'color': Colors.teal,
        'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (context) => const VehicleSelectionScreen())),
      },
      {
        'icon': Icons.bar_chart,
        'title': 'Relatórios',
        'color': Colors.orange,
        'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminReportsScreen())),
      },
      {
        'icon': Icons.manage_accounts,
        'title': 'Gerenciar Usuários',
        'color': Colors.blue,
        'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminUserManagementScreen())),
      },
      {
        'icon': Icons.edit_document,
        'title': 'Editar Veículos e Itens',
        'color': Colors.purple,
        'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminManagementScreen())),
      },
    ];

    return Scaffold(
      appBar: const CustomAppBar(title: 'Painel do Administrador'),
      // --- MUDANÇA PRINCIPAL AQUI ---
      body: GridView.builder(
        padding: const EdgeInsets.all(20.0), // Aumentei um pouco o padding geral
        // Este é o segredo da responsividade:
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 350, // Cada item terá no MÁXIMO 350 pixels de largura
          mainAxisSpacing: 20,      // Espaçamento vertical
          crossAxisSpacing: 20,     // Espaçamento horizontal
          childAspectRatio: 1.2,    // Proporção (largura / altura) do card
        ),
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