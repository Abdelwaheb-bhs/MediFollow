import 'package:laravel_project/api/patientModel.dart';

class Appointment {
  final int? id;
  final int patientId;
  final Patient? patient;
  final DateTime date;
  final String time;
  final String status;
  final String reasonForVisit;
  final String? notes;
  final double totalFee;
  final DateTime? canceledAt;
  final String? cancellationReason;

  Appointment({
    this.id,
    required this.patientId,
    this.patient,
    required this.date,
    required this.time,
    required this.status,
    required this.reasonForVisit,
    this.notes,
    required this.totalFee,
    this.canceledAt,
    this.cancellationReason,
  });

  String get patientName => patient?.fullName ?? 'Patient #$patientId';

  String get displayTime => time.length >= 5 ? time.substring(0, 5) : time;

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final patientJson = json['patient'];

    return Appointment(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      patientId: json['patient_id'] is int
          ? json['patient_id']
          : int.tryParse('${json['patient_id']}') ?? 0,
      patient: patientJson is Map
          ? Patient.fromJson(Map<String, dynamic>.from(patientJson))
          : null,
      date: DateTime.parse(json['date'].toString()),
      time: json['time']?.toString() ?? '',
      status: json['status']?.toString() ?? 'scheduled',
      reasonForVisit: json['reason_for_visit']?.toString() ?? 'Consultation',
      notes: json['notes']?.toString(),
      totalFee: double.tryParse('${json['total_fee']}') ?? 0,
      canceledAt: json['canceled_at'] != null
          ? DateTime.parse(json['canceled_at'].toString())
          : null,
      cancellationReason: json['cancellation_reason']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'date': date.toIso8601String().split('T')[0],
      'time': displayTime,
      'status': status,
      'reason_for_visit': reasonForVisit,
      'notes': notes,
      'total_fee': totalFee,
      'canceled_at': canceledAt?.toIso8601String(),
      'cancellation_reason': cancellationReason,
    };
  }
}
