import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:laravel_project/api/appointmentServices.dart';
import 'package:laravel_project/api/bookingDataTime.dart';
import 'package:laravel_project/api/patientModel.dart';
import 'package:laravel_project/api/patientServices.dart';
import 'package:laravel_project/utils/app_theme.dart';
import 'package:laravel_project/widgets/app_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final Patientservice _patientService = Patientservice();
  final AppointmentService _appointmentService = AppointmentService();
  final TextEditingController _reasonController =
      TextEditingController(text: 'Consultation');

  CalendarFormat _format = CalendarFormat.month;
  DateTime _focusDay = DateTime.now();
  DateTime _currentDay = DateTime.now();
  List<Patient> _patients = [];
  Patient? _selectedPatient;
  int? _currentIndex;
  bool _isWeekend = false;
  bool _dateSelected = false;
  bool _booking = false;
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token') ?? '';

    try {
      final patients = await _patientService.fetchpatients();
      if (!mounted) return;
      setState(() => _patients = patients);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(
            'Could not load patients: ${error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '')}',
          ),
        ),
      );
    }
  }

  bool get _canBook =>
      !_booking &&
      _selectedPatient != null &&
      _currentIndex != null &&
      _dateSelected &&
      !_isWeekend;

  Future<void> _bookAppointment() async {
    if (!_canBook) return;
    if (_token == null || _token!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in again to book.')),
      );
      return;
    }

    setState(() => _booking = true);
    final date = DateConverted.getDate(_currentDay);
    final time = DateConverted.getTime(_currentIndex!);

    try {
      await _appointmentService.createAppointmentFromBooking(
        patientId: _selectedPatient!.id!,
        date: date,
        day: DateConverted.getDay(_currentDay.weekday),
        time: time,
        token: _token!,
        reasonForVisit: _reasonController.text.trim().isEmpty
            ? 'Consultation'
            : _reasonController.text.trim(),
      );

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline_rounded,
            color: AppColors.accent,
            size: 48,
          ),
          title: const Text('Appointment booked'),
          content: Text(
            '${_selectedPatient!.fullName}\n${DateFormat('EEEE, d MMMM').format(_currentDay)} at ${DateConverted.getTimeLabel(_currentIndex!)}',
            textAlign: TextAlign.center,
          ),
          actions: [
            AppPrimaryButton(
              label: 'Done',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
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
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'New appointment',
      subtitle: 'Choose a patient, date and time',
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final calendar = _calendarCard();
            final details = Column(
              children: [
                _patientCard(),
                const SizedBox(height: 16),
                _timeCard(),
                const SizedBox(height: 16),
                _reasonField(),
              ],
            );

            return Column(
              children: [
                if (constraints.maxWidth >= 850)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 11, child: calendar),
                      const SizedBox(width: 20),
                      Expanded(flex: 9, child: details),
                    ],
                  )
                else ...[
                  calendar,
                  const SizedBox(height: 16),
                  details,
                ],
                const SizedBox(height: 20),
                _summaryCard(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _calendarCard() {
    final now = DateTime.now();

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: TableCalendar(
        focusedDay: _focusDay,
        firstDay: now,
        lastDay: now.add(const Duration(days: 365)),
        calendarFormat: _format,
        currentDay: _currentDay,
        rowHeight: 48,
        startingDayOfWeek: StartingDayOfWeek.monday,
        selectedDayPredicate: (day) => isSameDay(_currentDay, day),
        enabledDayPredicate: (day) =>
            !day.isBefore(DateUtils.dateOnly(DateTime.now())),
        headerStyle: const HeaderStyle(
          titleCentered: true,
          formatButtonVisible: false,
          titleTextStyle: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        daysOfWeekStyle: const DaysOfWeekStyle(
          weekdayStyle: TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
          weekendStyle: TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        calendarStyle: const CalendarStyle(
          outsideDaysVisible: false,
          todayDecoration: BoxDecoration(
            color: AppColors.primarySoft,
            shape: BoxShape.circle,
          ),
          todayTextStyle: TextStyle(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w800,
          ),
          selectedDecoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          selectedTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        availableCalendarFormats: const {CalendarFormat.month: 'Month'},
        onFormatChanged: (format) => setState(() => _format = format),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _currentDay = selectedDay;
            _focusDay = focusedDay;
            _dateSelected = true;
            _currentIndex = null;
            _isWeekend = selectedDay.weekday == DateTime.saturday ||
                selectedDay.weekday == DateTime.sunday;
          });
        },
      ),
    );
  }

  Widget _patientCard() {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: DropdownButtonFormField<Patient>(
        initialValue: _selectedPatient,
        decoration: const InputDecoration(
          labelText: 'Patient',
          prefixIcon: Icon(Icons.person_outline_rounded),
        ),
        hint: Text(
          _patients.isEmpty ? 'Loading patients...' : 'Select a patient',
        ),
        items: _patients
            .map(
              (patient) => DropdownMenuItem(
                value: patient,
                child: Text(
                  patient.fullName,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: (patient) => setState(() => _selectedPatient = patient),
      ),
    );
  }

  Widget _timeCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSectionHeader(
            title: 'Consultation time',
            subtitle: 'Weekdays, 9:00 AM to 4:00 PM',
          ),
          const SizedBox(height: 16),
          if (_isWeekend)
            const AppEmptyState(
              icon: Icons.event_busy_outlined,
              title: 'Weekend unavailable',
              message: 'Please select a weekday for this appointment.',
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(8, (index) {
                final selected = _currentIndex == index;
                return ChoiceChip(
                  label: Text(DateConverted.getTimeLabel(index)),
                  selected: selected,
                  onSelected: (_) => setState(() => _currentIndex = index),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.primarySoft,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _reasonField() {
    return TextField(
      controller: _reasonController,
      decoration: const InputDecoration(
        labelText: 'Reason for visit',
        prefixIcon: Icon(Icons.notes_outlined),
      ),
      textCapitalization: TextCapitalization.sentences,
    );
  }

  Widget _summaryCard() {
    final schedule = !_dateSelected
        ? 'Select a date and time'
        : '${DateFormat('EEE, d MMM yyyy').format(_currentDay)}${_currentIndex == null ? '' : ' • ${DateConverted.getTimeLabel(_currentIndex!)}'}';

    return AppCard(
      color: AppColors.primarySoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSectionHeader(title: 'Booking summary'),
          const SizedBox(height: 16),
          _summaryRow(
            Icons.person_outline_rounded,
            _selectedPatient?.fullName ?? 'No patient selected',
          ),
          const SizedBox(height: 12),
          _summaryRow(Icons.calendar_month_outlined, schedule),
          const SizedBox(height: 20),
          AppPrimaryButton(
            label: 'Confirm appointment',
            icon: Icons.check_rounded,
            busy: _booking,
            onPressed: _canBook ? _bookAppointment : null,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryDark),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
