import 'package:flutter/material.dart';
import 'package:laravel_project/api/patientModel.dart';
import 'package:laravel_project/pages/chatPage.dart';
import 'package:laravel_project/utils/app_theme.dart';
import 'package:laravel_project/widgets/app_ui.dart';
import 'package:laravel_project/widgets/patientForm.dart';

class PatientDetailsScreen extends StatefulWidget {
  final Patient patient;

  const PatientDetailsScreen({super.key, required this.patient});

  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends State<PatientDetailsScreen> {
  late Patient _patient = widget.patient;

  Future<void> _editPatient() async {
    final updated = await Navigator.push<Patient>(
      context,
      MaterialPageRoute(
        builder: (_) => PatientFormScreen(patient: _patient),
      ),
    );

    if (updated != null && mounted) {
      setState(() => _patient = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Patient record',
      subtitle: 'Personal and contact information',
      maxWidth: 900,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _PatientHero(patient: _patient),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _editPatient,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit patient'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatPage(patient: _patient),
                    ),
                  ),
                  icon: const Icon(Icons.smart_toy_outlined),
                  label: const Text('Ask AI'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const AppSectionHeader(title: 'Personal information'),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.wc_outlined,
                  label: 'Sex',
                  value: _patient.sex,
                ),
                const Divider(indent: 56),
                _InfoRow(
                  icon: Icons.bloodtype_outlined,
                  label: 'Blood group',
                  value: _patient.groupS,
                ),
                const Divider(indent: 56),
                _InfoRow(
                  icon: Icons.badge_outlined,
                  label: 'Civil status',
                  value: _patient.civilization,
                ),
                const Divider(indent: 56),
                _InfoRow(
                  icon: Icons.tag_rounded,
                  label: 'Patient ID',
                  value: '#${_patient.id ?? '-'}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const AppSectionHeader(title: 'Contact details'),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: _patient.email,
                ),
                const Divider(indent: 56),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: _patient.phone,
                ),
                const Divider(indent: 56),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: _patient.address,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientHero extends StatelessWidget {
  final Patient patient;

  const _PatientHero({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: InitialsAvatar(name: patient.fullName, size: 76),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.fullName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 10),
                AppBadge(
                  label: 'Patient #${patient.id ?? '-'}',
                  icon: Icons.verified_user_outlined,
                  color: Colors.white,
                  backgroundColor: const Color(0x26FFFFFF),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
