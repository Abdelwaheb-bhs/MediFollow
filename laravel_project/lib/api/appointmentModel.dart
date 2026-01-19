// lib/models/appointment_model.dart

class Appointment {
  final int? id;
  final int patientId;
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
    required this.date,
    required this.time,
    required this.status,
    required this.reasonForVisit,
    this.notes,
    required this.totalFee,
    this.canceledAt,
    this.cancellationReason,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      patientId: json['patient_id'],
      date: DateTime.parse(json['date']),
      time: json['time'],
      status: json['status'],
      reasonForVisit: json['reason_for_visit'],
      notes: json['notes'],
      totalFee: double.parse(json['total_fee'].toString()),
      canceledAt: json['canceled_at'] != null ? DateTime.parse(json['canceled_at']) : null,
      cancellationReason: json['cancellation_reason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'date': date.toIso8601String().split('T')[0],
      'time': time,
      'status': status,
      'reason_for_visit': reasonForVisit,
      'notes': notes,
      'total_fee': totalFee,
      'canceled_at': canceledAt?.toIso8601String(),
      'cancellation_reason': cancellationReason,
    };
  }
}