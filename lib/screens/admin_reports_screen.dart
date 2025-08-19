// lib/screens/admin_reports_screen.dart

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html; // Usando o pacote universal

import 'package:checklist/models/user_model.dart';
import 'package:checklist/models/vehicle_model.dart';
import 'package:checklist/services/pdf_export_service.dart';
import 'package:checklist/widgets/problem_preview_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class Submission {
  final String id;
  final DateTime submissionDate;
  final String userId;
  final String userDisplayName;
  final String vehicleName;
  final String vehicleLicensePlate;
  final Map<String, dynamic> items;
  final String userRole;
  final bool hasProblems;

  Submission({
    required this.id,
    required this.submissionDate,
    required this.userId,
    required this.userDisplayName,
    required this.vehicleName,
    required this.vehicleLicensePlate,
    required this.items,
    required this.userRole,
    required this.hasProblems,
  });
}

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final PdfExportService _pdfExportService = PdfExportService();
  DateTime? _startDate;
  DateTime? _endDate;
  Vehicle? _selectedVehicle;
  UserModel? _selectedUser;

  List<Vehicle> _vehicles = [];
  List<UserModel> _users = [];
  List<Submission> _submissions = [];
  List<QueryDocumentSnapshot> _rawDocs = [];
  bool _isLoading = true;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final vehiclesSnapshot =
        await FirebaseFirestore.instance.collection('vehicles').get();
    final vehicleList =
        vehiclesSnapshot.docs.map((doc) => Vehicle.fromFirestore(doc)).toList();

    final usersSnapshot =
        await FirebaseFirestore.instance.collection('users').get();
    final userList =
        usersSnapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();

    if (mounted) {
      setState(() {
        _vehicles = vehicleList;
        _users = userList;
        _isLoading = false;
      });
    }
  }

  Future<void> _performSearch() async {
    setState(() => _isSearching = true);

    Query query = FirebaseFirestore.instance
        .collection('checklistSubmissions')
        .orderBy('submissionDate', descending: true);

    if (_startDate != null) {
      query = query.where('submissionDate', isGreaterThanOrEqualTo: _startDate);
    }
    if (_endDate != null) {
      query = query.where('submissionDate',
          isLessThanOrEqualTo: _endDate!.add(const Duration(days: 1)));
    }
    if (_selectedVehicle != null) {
      query = query.where('vehicleId', isEqualTo: _selectedVehicle!.id);
    }
    if (_selectedUser != null) {
      query = query.where('userId', isEqualTo: _selectedUser!.uid);
    }

    final submissionsSnapshot = await query.get();
    final rawDocs = submissionsSnapshot.docs;

    final results = <Submission>[];
    for (var doc in rawDocs) {
      final data = doc.data() as Map<String, dynamic>;
      final userId = data['userId'];
      String userRole = 'user';

      final userDoc =
          await FirebaseFirestore.instance.collection('users').doc(userId).get();
      if (userDoc.exists) {
        userRole = (userDoc.data() as Map<String, dynamic>)['role'] ?? 'user';
      }

      results.add(Submission(
        id: doc.id,
        submissionDate: (data['submissionDate'] as Timestamp).toDate(),
        userId: userId,
        userDisplayName: data['userDisplayName'] ?? 'N/A',
        vehicleName: data['vehicleName'] ?? 'N/A',
        vehicleLicensePlate: data['vehicleLicensePlate'] ?? 'N/A',
        items: data['items'] ?? {},
        userRole: userRole,
        hasProblems: data['hasProblems'] ?? false,
      ));
    }

    if (mounted) {
      setState(() {
        _submissions = results;
        _rawDocs = rawDocs;
        _isSearching = false;
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _selectedVehicle = null;
      _selectedUser = null;
      _submissions = [];
      _rawDocs = [];
    });
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _showExportOptions() {
    if (_submissions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não há dados para exportar.')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (bottomSheetContext) => Wrap(
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.visibility),
            title: const Text('Visualizar PDF'),
            onTap: () async {
              Navigator.pop(bottomSheetContext);
              final pdfBytes = await _pdfExportService.createPdf(_submissions);
              await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
            },
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text('Compartilhar PDF'),
            onTap: () async {
              Navigator.pop(bottomSheetContext);
              final pdfBytes = await _pdfExportService.createPdf(_submissions);
              final xFile = XFile.fromData(
                pdfBytes,
                mimeType: 'application/pdf',
                name: 'RelatorioChecklist.pdf',
              );
              await Share.shareXFiles([xFile], text: 'Segue o relatório de checklists.');
            },
          ),
          ListTile(
            leading: const Icon(Icons.save_alt),
            title: const Text('Salvar PDF'),
            onTap: () async {
              Navigator.pop(bottomSheetContext);
              final messenger = ScaffoldMessenger.of(context);
              try {
                final pdfBytes = await _pdfExportService.createPdf(_submissions);
                
                // --- LÓGICA CORRIGIDA E FINAL ---
                if (kIsWeb) {
                  // Na web, criamos um link de download e clicamos nele.
                  final blob = html.Blob([pdfBytes], 'application/pdf');
                  final url = html.Url.createObjectUrlFromBlob(blob);
                  final anchor = html.AnchorElement(href: url)
                    ..setAttribute("download", 'RelatorioChecklist_${DateTime.now().millisecondsSinceEpoch}.pdf')
                    ..click();
                  html.Url.revokeObjectUrl(url);
                } else {
                  // Lógica original para Mobile/Desktop
                  final directory = await getDownloadsDirectory();
                  if (directory != null) {
                    final file = File('${directory.path}/RelatorioChecklist_${DateTime.now().millisecondsSinceEpoch}.pdf');
                    await file.writeAsBytes(pdfBytes);
                    messenger.showSnackBar(
                      SnackBar(content: Text('PDF salvo em: ${file.path}')),
                    );
                  } else {
                     messenger.showSnackBar(
                      const SnackBar(content: Text('Não foi possível encontrar o diretório para salvar.')),
                    );
                  }
                }
              } catch (e) {
                 messenger.showSnackBar(
                    SnackBar(content: Text('Erro ao salvar PDF: $e')),
                  );
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerar Relatórios'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _selectDateRange(context),
                        icon: const Icon(Icons.date_range),
                        label: Text(_startDate == null
                            ? 'Selecionar Período'
                            : 'De: ${formatter.format(_startDate!)} Até: ${formatter.format(_endDate!)}'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<Vehicle>(
                        value: _selectedVehicle,
                        decoration:
                            const InputDecoration(labelText: 'Filtrar por Veículo'),
                        items: _vehicles.map((Vehicle vehicle) {
                          return DropdownMenuItem<Vehicle>(
                            value: vehicle,
                            child: Text(vehicle.name),
                          );
                        }).toList(),
                        onChanged: (Vehicle? newValue) {
                          setState(() {
                            _selectedVehicle = newValue;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<UserModel>(
                        value: _selectedUser,
                        decoration: const InputDecoration(
                            labelText: 'Filtrar por Utilizador'),
                        items: _users.map((UserModel user) {
                          return DropdownMenuItem<UserModel>(
                            value: user,
                            child: Text(user.displayName),
                          );
                        }).toList(),
                        onChanged: (UserModel? newValue) {
                          setState(() {
                            _selectedUser = newValue;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _performSearch,
                              icon: const Icon(Icons.search),
                              label: const Text('Buscar'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: _clearFilters,
                            tooltip: 'Limpar Filtros',
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _submissions.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'Nenhum resultado encontrado. Use os filtros acima para gerar um relatório.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _submissions.length,
                        itemBuilder: (context, index) {
                          final submission = _submissions[index];
                          final rawDocData =
                              _rawDocs[index].data() as Map<String, dynamic>;
                          final bool isAdminSubmission =
                              submission.userRole == 'admin';

                          final IconData leadingIcon;
                          final Color leadingColor;

                          if (submission.hasProblems) {
                            leadingIcon = Icons.warning_amber_rounded;
                            leadingColor = Colors.amber.shade700;
                          } else {
                            leadingIcon = Icons.fact_check;
                            leadingColor = isAdminSubmission
                                ? Colors.deepPurple
                                : Theme.of(context).primaryColor;
                          }

                          return Card(
                            color: isAdminSubmission
                                ? Colors.deepPurple.shade50
                                : null,
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: ListTile(
                              leading: Icon(
                                leadingIcon,
                                color: leadingColor,
                              ),
                              title: Text(
                                '${submission.vehicleName} (${submission.vehicleLicensePlate})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Por: ${submission.userDisplayName}\nEm: ${formatter.format(submission.submissionDate)} às ${DateFormat.Hm().format(submission.submissionDate)}',
                              ),
                              isThreeLine: true,
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return ProblemPreviewDialog(
                                      submissionData: rawDocData,
                                      submissionId: submission.id,
                                    );
                                  },
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: _submissions.isNotEmpty
          ? FloatingActionButton(
              onPressed: _showExportOptions,
              child: const Icon(Icons.picture_as_pdf),
              tooltip: 'Exportar para PDF',
            )
          : null,
    );
  }
}