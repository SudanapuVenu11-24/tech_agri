import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String bookingId;
  final String userId;
  final String equipmentId;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // Pending, Approved, Completed, Cancelled
  final double amount;

  BookingModel({
    required this.bookingId,
    required this.userId,
    required this.equipmentId,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.amount,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      bookingId: map['bookingId'] ?? '',
      userId: map['userId'] ?? '',
      equipmentId: map['equipmentId'] ?? '',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      status: map['status'] ?? 'Pending',
      amount: (map['amount'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'userId': userId,
      'equipmentId': equipmentId,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'status': status,
      'amount': amount,
    };
  }
}
