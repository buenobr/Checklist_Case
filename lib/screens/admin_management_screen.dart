import 'package:checklist/widgets/admin_checklist_items_tab.dart';
import 'package:checklist/widgets/admin_vehicles_tab.dart';
import 'package:checklist/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';

class AdminManagementScreen extends StatelessWidget {
  const AdminManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Editar Veículos e Itens',
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(kToolbarHeight),
            child: Padding(
              // Diminuí o padding vertical e removi o horizontal do fundo
              padding: const EdgeInsets.only(bottom: 8.0, left: 8.0, right: 8.0),
              child: TabBar(
                // --- ESTILIZAÇÃO FINAL ---
                labelColor: Colors.white, // Cor do texto da aba selecionada (BRANCO)
                unselectedLabelColor: Colors.white70, // Cor do texto da aba não selecionada
                indicatorSize: TabBarIndicatorSize.tab,
                
                // Remove a linha preta (a tarja) de baixo
                dividerHeight: 0, 

                // O indicador agora é o próprio "botão"
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).primaryColor,
                ),
                
                tabs: const [
                  Tab(
                    child: Align(
                      alignment: Alignment.center,
                      child: Text('VEÍCULOS'),
                    ),
                  ),
                  Tab(
                    child: Align(
                      alignment: Alignment.center,
                      child: Text('ITENS'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            AdminVehiclesTab(),
            AdminChecklistItemsTab(),
          ],
        ),
      ),
    );
  }
}