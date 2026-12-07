import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:laravel_project/api/appointmentModel.dart';
import 'package:laravel_project/api/appointmentServices.dart';
import 'package:laravel_project/pages/appointmentPage.dart';
import 'package:laravel_project/utils/app_theme.dart';
import 'package:laravel_project/widgets/app_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum _AppointmentFilter { all, today, upcoming, completed, canceled }

extension on _AppointmentFilter {
  String get label => switch (this) {
        _AppointmentFilter.all => 'All',
        _AppointmentFilter.today => 'Today',
        _AppointmentFilter.upcoming => 'Upcoming',
        _AppointmentFilter.completed => 'Completed',
        _AppointmentFilter.canceled => 'Canceled',
      };
}

class AppointmentListScreen extends StatefulWidget {
  final AppointmentService? appointmentService;

  const AppointmentListScreen({super.key, this.appointmentService});

  @override
  State<AppointmentListScreen> createState() => _AppointmentListScreenState();
}

class _AppointmentListScreenState extends State<AppointmentListScreen> {
  late final AppointmentService _service =
      widget.appointmentService ?? AppointmentService();
  final TextEditingController _searchController = TextEditingController();

  List<Appointment> _appointments = [];
  bool _isLoading = true;
  String? _error;
  String _token = '';
  String _query = '';
  _AppointmentFilter _filter = _AppointmentFilter.all;
  int? _busyAppointmentId;

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Appointment> get _visibleAppointments {
    final today = DateUtils.dateOnly(DateTime.now());
    final query = _query.toLowerCase();

    return _appointments.where((appointment) {
      final date = DateUtils.dateOnly(appointment.date);
      final matchesFilter = switch (_filter) {
        _AppointmentFilter.all => true,
        _AppointmentFilter.today => DateUtils.isSameDay(date, today),
        _AppointmentFilter.upcoming =>
          appointment.status == 'scheduled' && !date.isBefore(today),
        _AppointmentFilter.completed => appointment.status == 'completed',
        _AppointmentFilter.canceled => appointment.status == 'canceled',
      };

      if (!matchesFilter) return false;
      if (query.isEmpty) return true;

      return appointment.patientName.toLowerCase().contains(query) ||
          appointment.reasonForVisit.toLowerCase().contains(query) ||
          appointment.status.toLowerCase().contains(query) ||
          DateFormat('d MMM yyyy').format(appointment.date).contains(query);
    }).toList();
  }

  Future<void> _fetchAppointments() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('token') ?? '';
      if (_token.isEmpty) {
        throw Exception('Your session has expired. Please log in again.');
      }

      final appointments = List<Appointment>.from(
        await _service.getAppointments(_token),
      );
      appointments.sort((a, b) {
        final dateComparison = a.date.compareTo(b.date);
        return dateComparison != 0 ? dateComparison : a.time.compareTo(b.time);
      });

      if (!mounted) return;
      setState(() {
        _appointments = appointments;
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

  Future<void> _bookAppointment() async {
    final booked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const BookingPage()),
    );

    if (booked == true && mounted) {
      setState(() => _isLoading = true);
      await _fetchAppointments();
    }
  }

  Future<void> _markCompleted(Appointment appointment) async {
    await _runAction(
      appointment,
      successMessage: 'Appointment marked as completed',
      action: () => _service.updateStatus(
        appointmentId: appointment.id!,
        status: 'completed',
        token: _token,
      ),
    );
  }

  Future<void> _confirmCancellation(Appointment appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.event_busy_outlined,
          color: AppColors.danger,
          size: 36,
        ),
        title: const Text('Cancel appointment?'),
        content: Text(
          'Cancel ${appointment.patientName}\'s appointment on ${DateFormat('d MMMM yyyy').format(appointment.date)} at ${appointment.displayTime}? The record will remain in the appointment history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep appointment'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel appointment'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await _runAction(
      appointment,
      successMessage: 'Appointment canceled',
      action: () => _service.cancelAppointment(appointment.id!, _token),
    );
  }

  Future<void> _runAction(
    Appointment appointment, {
    required String successMessage,
    required Future<Appointment> Function() action,
  }) async {
    if (_busyAppointmentId != null || appointment.id == null) return;
    setState(() => _busyAppointmentId = appointment.id);

    try {
      await action();
      await _fetchAppointments();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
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
    } finally {
      if (mounted) setState(() => _busyAppointmentId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Appointments',
      subtitle: '${_appointments.length} appointment records',
      maxWidth: 1000,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bookAppointment,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New appointment'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _appointments.isEmpty) {
      return AppEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load appointments',
        message: _error!,
        action: AppPrimaryButton(
          label: 'Try again',
          icon: Icons.refresh_rounded,
          expand: false,
          onPressed: () {
            setState(() => _isLoading = true);
            _fetchAppointments();
          },
        ),
      );
    }

    final visibleAppointments = _visibleAppointments;

    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value.trim()),
          decoration: InputDecoration(
            hintText: 'Search by patient, reason or status',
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
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _AppointmentFilter.values.map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter.label),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    labelStyle: TextStyle(
                      color: _filter == filter
                          ? Colors.white
                          : AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide(
                      color: _filter == filter
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        AppSectionHeader(
          title: _filter == _AppointmentFilter.all
              ? 'Appointment schedule'
              : '${_filter.label} appointments',
          subtitle: '${visibleAppointments.length} shown',
        ),
        const SizedBox(height: 12),
        Expanded(
          child: visibleAppointments.isEmpty
              ? AppEmptyState(
                  icon: _appointments.isEmpty
                      ? Icons.calendar_month_outlined
                      : Icons.event_available_outlined,
                  title: _appointments.isEmpty
                      ? 'No appointments yet'
                      : 'No matching appointments',
                  message: _appointments.isEmpty
                      ? 'Book your first appointment to start building the clinic schedule.'
                      : 'Try another search or clear the selected filter.',
                  action: _appointments.isEmpty
                      ? AppPrimaryButton(
                          label: 'Book appointment',
                          icon: Icons.add_rounded,
                          expand: false,
                          onPressed: _bookAppointment,
                        )
                      : TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _query = '';
                              _filter = _AppointmentFilter.all;
                            });
                          },
                          child: const Text('Clear filters'),
                        ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchAppointments,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: visibleAppointments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final appointment = visibleAppointments[index];
                      return _AppointmentCard(
                        appointment: appointment,
                        busy: _busyAppointmentId == appointment.id,
                        onTap: () => _showAppointmentDetails(appointment),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  void _showAppointmentDetails(Appointment appointment) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      appointment.patientName,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                  ),
                  _StatusBadge(status: appointment.status),
                ],
              ),
              const SizedBox(height: 20),
              _DetailRow(
                icon: Icons.calendar_month_outlined,
                label: 'Date',
                value: DateFormat(
                  'EEEE, d MMMM yyyy',
                ).format(appointment.date),
              ),
              _DetailRow(
                icon: Icons.schedule_outlined,
                label: 'Time',
                value: appointment.displayTime,
              ),
              _DetailRow(
                icon: Icons.notes_outlined,
                label: 'Reason for visit',
                value: appointment.reasonForVisit,
              ),
              if (appointment.notes?.isNotEmpty == true)
                _DetailRow(
                  icon: Icons.description_outlined,
                  label: 'Notes',
                  value: appointment.notes!,
                ),
              if (appointment.totalFee > 0)
                _DetailRow(
                  icon: Icons.payments_outlined,
                  label: 'Total fee',
                  value: appointment.totalFee.toStringAsFixed(2),
                ),
              if (appointment.cancellationReason?.isNotEmpty == true)
                _DetailRow(
                  icon: Icons.cancel_outlined,
                  label: 'Cancellation reason',
                  value: appointment.cancellationReason!,
                ),
              if (appointment.status == 'scheduled') ...[
                const SizedBox(height: 12),
                AppPrimaryButton(
                  label: 'Mark as completed',
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _markCompleted(appointment);
                  },
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _confirmCancellation(appointment);
                    },
                    icon: const Icon(Icons.event_busy_outlined),
                    label: const Text('Cancel appointment'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final bool busy;
  final VoidCallback onTap;

  const _AppointmentCard({
    required this.appointment,
    required this.busy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: busy ? null : onTap,
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 62,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(
                  DateFormat('MMM').format(appointment.date).toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('d').format(appointment.date),
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.patientName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_outlined,
                      size: 17,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      appointment.displayTime,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  appointment.reasonForVisit,
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 10),
                _StatusBadge(status: appointment.status),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.muted,
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'completed' => AppColors.accent,
      'canceled' => AppColors.danger,
      _ => AppColors.primary,
    };
    final label = status.isEmpty
        ? 'Scheduled'
        : '${status[0].toUpperCase()}${status.substring(1)}';

    return AppBadge(label: label, color: color);
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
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
