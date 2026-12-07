import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laravel_project/api/appointmentModel.dart';
import 'package:laravel_project/api/appointmentServices.dart';
import 'package:laravel_project/api/bookingDataTime.dart';
import 'package:laravel_project/api/patientModel.dart';
import 'package:laravel_project/pages/appointmentListPage.dart';
import 'package:laravel_project/pages/loginPage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAppointmentService extends AppointmentService {
  FakeAppointmentService(this.appointments);

  final List<Appointment> appointments;

  @override
  Future<List<Appointment>> getAppointments(String token) async => appointments;
}

void main() {
  group('Patient model', () {
    test('parses a full API payload', () {
      final patient = Patient.fromJson({
        'id': 1,
        'firstName': 'Amina',
        'lastName': 'Benali',
        'sex': 'Female',
        'groupS': 'A+',
        'address': 'Algiers',
        'civilization': 'Citizen',
        'email': 'amina@example.com',
        'phone': '+213600000001',
        'created_at': '2026-12-01T10:00:00.000000Z',
        'updated_at': '2026-12-01T10:00:00.000000Z',
      });

      expect(patient.id, 1);
      expect(patient.fullName, 'Amina Benali');
      expect(patient.groupS, 'A+');
      expect(patient.phone, '+213600000001');
    });

    test('tolerates null optional fields from the API', () {
      final patient = Patient.fromJson({
        'id': 2,
        'firstName': 'Omar',
        'lastName': null,
        'sex': 'Male',
        'groupS': null,
        'address': 'Oran',
        'civilization': 'Citizen',
        'email': 'omar@example.com',
        'phone': null,
      });

      expect(patient.lastName, '');
      expect(patient.groupS, '');
      expect(patient.phone, '');
      expect(patient.fullName, 'Omar');
    });

    test('toJson round-trips the API contract', () {
      final patient = Patient(
        id: 3,
        firstName: 'Sara',
        lastName: 'Kaci',
        sex: 'Female',
        groupS: 'O-',
        address: 'Constantine',
        civilization: 'Citizen',
        email: 'sara@example.com',
        phone: '+213600000003',
      );

      final json = patient.toJson();
      expect(json.containsKey('id'), isFalse);
      expect(Patient.fromJson({...json, 'id': 3}).fullName, 'Sara Kaci');
    });
  });

  group('Appointment model', () {
    test('parses the schedule and nested patient relation', () {
      final appointment = Appointment.fromJson({
        'id': 10,
        'patient_id': 1,
        'date': '2026-12-08T00:00:00.000000Z',
        'time': '09:30:00',
        'status': 'scheduled',
        'reason_for_visit': 'Follow-up',
        'total_fee': '120.00',
        'patient': {
          'id': 1,
          'firstName': 'Amina',
          'lastName': 'Benali',
          'sex': 'Female',
          'groupS': 'A+',
          'address': 'Algiers',
          'civilization': 'Citizen',
          'email': 'amina@example.com',
          'phone': '+213600000001',
        },
      });

      expect(appointment.patientName, 'Amina Benali');
      expect(appointment.displayTime, '09:30');
      expect(appointment.totalFee, 120);
      expect(appointment.toJson()['time'], '09:30');
    });

    test('falls back to the patient ID when the relation is absent', () {
      final appointment = Appointment.fromJson({
        'id': 11,
        'patient_id': 7,
        'date': '2026-12-08',
        'time': '10:00',
        'status': 'canceled',
        'reason_for_visit': null,
        'total_fee': null,
      });

      expect(appointment.patientName, 'Patient #7');
      expect(appointment.reasonForVisit, 'Consultation');
      expect(appointment.totalFee, 0);
    });
  });

  group('DateConverted (API contract)', () {
    test('returns ISO dates for the appointments API', () {
      expect(DateConverted.getDate(DateTime(2026, 12, 2)), '2026-12-02');
    });

    test('returns 24h times accepted by the API', () {
      expect(DateConverted.getTime(0), '09:00');
      expect(DateConverted.getTime(3), '12:00');
      expect(DateConverted.getTime(4), '13:00');
      expect(DateConverted.getTime(7), '16:00');
    });

    test('returns readable labels for the UI', () {
      expect(DateConverted.getTimeLabel(0), '9:00 AM');
      expect(DateConverted.getTimeLabel(4), '1:00 PM');
    });
  });

  testWidgets('appointment list renders patient records and filters by status',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'token': 'test-token'});
    final patient = Patient(
      id: 1,
      firstName: 'Amina',
      lastName: 'Benali',
      sex: 'Female',
      groupS: 'A+',
      address: 'Algiers',
      civilization: 'Citizen',
      email: 'amina@example.com',
      phone: '+213600000001',
    );
    final appointments = [
      Appointment(
        id: 1,
        patientId: 1,
        patient: patient,
        date: DateTime.now().add(const Duration(days: 1)),
        time: '09:00:00',
        status: 'scheduled',
        reasonForVisit: 'Consultation',
        totalFee: 0,
      ),
      Appointment(
        id: 2,
        patientId: 2,
        date: DateTime.now().subtract(const Duration(days: 1)),
        time: '14:00:00',
        status: 'canceled',
        reasonForVisit: 'Follow-up',
        totalFee: 0,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: AppointmentListScreen(
          appointmentService: FakeAppointmentService(appointments),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Amina Benali'), findsOneWidget);
    expect(find.text('Patient #2'), findsOneWidget);
    expect(find.text('Consultation'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Canceled'));
    await tester.pumpAndSettle();

    expect(find.text('Amina Benali'), findsNothing);
    expect(find.text('Patient #2'), findsOneWidget);
    expect(find.text('1 shown'), findsOneWidget);
  });

  testWidgets('login page renders and validates input',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('E-Cabinet'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
