import 'package:checklist/screens/admin_management_screen.dart';
import 'package:checklist/screens/admin_reports_screen.dart'; // NOVO IMPORT
import 'package:checklist/screens/admin_user_management_screen.dart';
import 'package:checklist/screens/vehicle_selection_screen.dart';
import 'package:checklist/widgets/custom_app_bar.dart';
import 'package:checklist/widgets/dashboard_card.dart';
import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Painel do Administrador'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            DashboardCard(
              icon: Icons.checklist,
              title: 'Realizar Checklist',
              color: Colors.teal,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const VehicleSelectionScreen()));
              },
            ),
            DashboardCard(
              icon: Icons.bar_chart,
              title: 'Relatórios',
              color: Colors.orange,
              onTap: () {
                // **ALTERAÇÃO AQUI**
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminReportsScreen()));
              },
            ),
            DashboardCard(
              icon: Icons.manage_accounts,
              title: 'Gerenciar Usuários',
              color: Colors.blue,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminUserManagementScreen()));
              },
            ),
            DashboardCard(
              icon: Icons.edit_document,
              title: 'Editar Veículos e Itens',
              color: Colors.purple,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminManagementScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}