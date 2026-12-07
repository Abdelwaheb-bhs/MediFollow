import 'package:flutter/material.dart';
import 'package:laravel_project/api/patientModel.dart';
import 'package:laravel_project/api/patientServices.dart';
import 'package:laravel_project/utils/app_theme.dart';
import 'package:laravel_project/widgets/app_ui.dart';

class PatientFormScreen extends StatefulWidget {
  final Patient? patient;

  const PatientFormScreen({super.key, this.patient});

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Patientservice _patientService = Patientservice();

  late String _firstName = widget.patient?.firstName ?? '';
  late String _lastName = widget.patient?.lastName ?? '';
  late String _sex = widget.patient?.sex ?? '';
  late String _groups = widget.patient?.groupS ?? '';
  late String _address = widget.patient?.address ?? '';
  late String _civilization = widget.patient?.civilization ?? '';
  late String _email = widget.patient?.email ?? '';
  late String _phone = widget.patient?.phone ?? '';
  bool _submitting = false;

  Future<void> _submitForm() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _submitting = true);

    final patientToSubmit = Patient(
      id: widget.patient?.id,
      firstName: _firstName,
      lastName: _lastName,
      sex: _sex,
      groupS: _groups,
      address: _address,
      civilization: _civilization,
      email: _email,
      phone: _phone,
    );

    try {
      final saved = widget.patient == null
          ? await _patientService.createPatient(patientToSubmit)
          : await _patientService.updatePatient(patientToSubmit);

      if (mounted) Navigator.pop(context, saved);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.danger,
            content: Text(
              error.toString().replaceFirst(RegExp(r'^Exception:\s*'), ''),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.patient != null;

    return AppScaffold(
      title: isEditing ? 'Edit patient' : 'New patient',
      subtitle: isEditing
          ? 'Update the stored patient record'
          : 'Create a new patient record',
      maxWidth: 850,
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionHeader(
                      title: 'Personal information',
                      subtitle: 'Basic identity and clinical details',
                    ),
                    const SizedBox(height: 20),
                    _responsiveFields([
                      _buildTextField(
                        'First name',
                        Icons.person_outline,
                        initialValue: _firstName,
                        onSaved: (value) => _firstName = value,
                      ),
                      _buildTextField(
                        'Last name',
                        Icons.person_outline,
                        initialValue: _lastName,
                        onSaved: (value) => _lastName = value,
                      ),
                      _buildDropdown(
                        label: 'Sex',
                        icon: Icons.wc_outlined,
                        value: _sex,
                        options: _options(['Female', 'Male', 'Other'], _sex),
                        onChanged: (value) =>
                            setState(() => _sex = value ?? ''),
                      ),
                      _buildDropdown(
                        label: 'Blood group',
                        icon: Icons.bloodtype_outlined,
                        value: _groups,
                        options: _options(
                          ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
                          _groups,
                        ),
                        onChanged: (value) =>
                            setState(() => _groups = value ?? ''),
                      ),
                      _buildTextField(
                        'Civil status',
                        Icons.badge_outlined,
                        initialValue: _civilization,
                        onSaved: (value) => _civilization = value,
                      ),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionHeader(
                      title: 'Contact details',
                      subtitle: 'How the clinic can reach this patient',
                    ),
                    const SizedBox(height: 20),
                    _responsiveFields([
                      _buildTextField(
                        'Email address',
                        Icons.email_outlined,
                        initialValue: _email,
                        keyboardType: TextInputType.emailAddress,
                        onSaved: (value) => _email = value,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter Email address';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      _buildTextField(
                        'Phone number',
                        Icons.phone_outlined,
                        initialValue: _phone,
                        keyboardType: TextInputType.phone,
                        onSaved: (value) => _phone = value,
                      ),
                      _buildTextField(
                        'Address',
                        Icons.location_on_outlined,
                        initialValue: _address,
                        onSaved: (value) => _address = value,
                      ),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppPrimaryButton(
                label: isEditing ? 'Save changes' : 'Create patient',
                icon: Icons.check_rounded,
                busy: _submitting,
                onPressed: _submitForm,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _options(List<String> defaults, String current) {
    return {...defaults, if (current.isNotEmpty) current}.toList();
  }

  Widget _responsiveFields(List<Widget> fields) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 2 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 16) / columns;

        return Wrap(
          spacing: 16,
          children: fields
              .map((field) => SizedBox(width: width, child: field))
              .toList(),
        );
      },
    );
  }

  Widget _buildTextField(
    String label,
    IconData icon, {
    required void Function(String) onSaved,
    TextInputType? keyboardType,
    String? initialValue,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        initialValue: initialValue,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
        ),
        keyboardType: keyboardType,
        validator: validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter $label';
              }
              return null;
            },
        onSaved: (value) => onSaved(value?.trim() ?? ''),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value.isEmpty ? null : value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
        ),
        hint: Text('Select $label'),
        items: options
            .map(
              (option) => DropdownMenuItem(
                value: option,
                child: Text(option),
              ),
            )
            .toList(),
        onChanged: onChanged,
        validator: (value) =>
            value == null || value.isEmpty ? 'Please select $label' : null,
      ),
    );
  }
}
