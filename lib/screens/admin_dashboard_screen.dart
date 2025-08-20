import 'package:checklist/screens/admin_management_screen.dart';
import 'package:checklist/screens/admin_rejected_users_screen.dart';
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
    final List<Map<String, dynamic>> dashboardItems = [
      {
        'icon': Icons.checklist,
        'title': 'Realizar Checklist',
        'color': Colors.teal,
        'onTap': () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const VehicleSelectionScreen())),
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
        'title': 'Gerir Utilizadores',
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
        'onTap': () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const AdminManagementScreen())),
      },
      {
        'icon': Icons.delete_sweep,
        'title': 'Utilizadores Rejeitados',
        'color': Colors.red.shade700,
        'onTap': () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const AdminRejectedUsersScreen())),
      },
    ];

    return Scaffold(
      appBar:
          const CustomAppBar(title: 'Painel do Administrador', isAdmin: true),
      body: LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount = 2;
          double childAspectRatio = 1.2;

          if (constraints.maxWidth > 1100) {
            crossAxisCount = 5;
            childAspectRatio = 1.3;
          } else if (constraints.maxWidth > 800) {
            crossAxisCount = 4;
            childAspectRatio = 1.2;
          } else if (constraints.maxWidth > 600) {
            crossAxisCount = 3;
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: childAspectRatio,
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
          );
        },
      ),
    );
  }
}