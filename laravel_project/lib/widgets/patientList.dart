import 'package:flutter/material.dart';
import 'package:laravel_project/api/patientModel.dart';
import 'package:laravel_project/api/patientServices.dart';
import 'package:laravel_project/utils/app_theme.dart';
import 'package:laravel_project/widgets/app_ui.dart';
import 'package:laravel_project/widgets/patientCard.dart';
import 'package:laravel_project/widgets/patientDetails.dart';
import 'package:laravel_project/widgets/patientForm.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  final Patientservice _patientService = Patientservice();
  final TextEditingController _searchController = TextEditingController();
  List<Patient> _patients = [];
  bool _isLoading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _fetchPatients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Patient> get _visiblePatients {
    if (_query.isEmpty) return _patients;
    final query = _query.toLowerCase();
    return _patients.where((patient) {
      return patient.fullName.toLowerCase().contains(query) ||
          patient.email.toLowerCase().contains(query) ||
          patient.phone.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _fetchPatients() async {
    try {
      final patients = await _patientService.fetchpatients();
      if (!mounted) return;
      setState(() {
        _patients = patients;
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      });
    }
  }

  Future<void> _navigateToPatientForm({Patient? patient}) async {
    final result = await Navigator.push<Patient>(
      context,
      MaterialPageRoute(
        builder: (_) => PatientFormScreen(patient: patient),
      ),
    );

    if (result != null) {
      await _fetchPatients();
    }
  }

  Future<void> _confirmDelete(Patient patient) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.delete_outline,
          color: AppColors.danger,
          size: 32,
        ),
        title: const Text('Delete patient?'),
        content: Text(
          '${patient.fullName} and their appointment history will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deletePatient(patient);
    }
  }

  Future<void> _deletePatient(Patient patient) async {
    try {
      await _patientService.deletePatient(patient.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${patient.fullName} was deleted')),
      );
      await _fetchPatients();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(
            error.toString().replaceFirst(RegExp(r'^Exception:\s*'), ''),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Patients',
      subtitle: '${_patients.length} patient records',
      maxWidth: 950,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToPatientForm(),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('New patient'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _patients.isEmpty) {
      return AppEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load patients',
        message: _error!,
        action: AppPrimaryButton(
          label: 'Try again',
          icon: Icons.refresh_rounded,
          expand: false,
          onPressed: () {
            setState(() => _isLoading = true);
            _fetchPatients();
          },
        ),
      );
    }

    final visiblePatients = _visiblePatients;

    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value.trim()),
          decoration: InputDecoration(
            hintText: 'Search by name, email or phone',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 20),
        AppSectionHeader(
          title: _query.isEmpty ? 'Patient records' : 'Search results',
          subtitle: '${visiblePatients.length} shown',
        ),
        const SizedBox(height: 12),
        Expanded(
          child: visiblePatients.isEmpty
              ? AppEmptyState(
                  icon: _query.isEmpty
                      ? Icons.people_alt_outlined
                      : Icons.person_search_outlined,
                  title: _query.isEmpty
                      ? 'No patients yet'
                      : 'No matching patients',
                  message: _query.isEmpty
                      ? 'Add your first patient to start building your clinic records.'
                      : 'Try a different name, email address or phone number.',
                  action: _query.isEmpty
                      ? AppPrimaryButton(
                          label: 'Add patient',
                          icon: Icons.person_add_alt_1_rounded,
                          expand: false,
                          onPressed: () => _navigateToPatientForm(),
                        )
                      : null,
                )
              : RefreshIndicator(
                  onRefresh: _fetchPatients,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: visiblePatients.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final patient = visiblePatients[index];
                      return PatientCard(
                        name: patient.fullName,
                        phone: patient.phone,
                        gender: patient.sex,
                        bloodGroup: patient.groupS,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PatientDetailsScreen(
                              patient: patient,
                            ),
                          ),
                        ).then((_) => _fetchPatients()),
                        onEdit: () => _navigateToPatientForm(patient: patient),
                        onDelete: () => _confirmDelete(patient),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
