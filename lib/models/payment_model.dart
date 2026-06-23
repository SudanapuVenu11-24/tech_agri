import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String paymentId;
  final String bookingId;
  final double amount;
  final String paymentStatus; // Success, Failed, Pending
  final DateTime paymentDate;

  PaymentModel({
    required this.paymentId,
    required this.bookingId,
    required this.amount,
    required this.paymentStatus,
    required this.paymentDate,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      paymentId: map['paymentId'] ?? '',
      bookingId: map['bookingId'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      paymentStatus: map['paymentStatus'] ?? 'Pending',
      paymentDate: (map['paymentDate'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'paymentId': paymentId,
      'bookingId': bookingId,
      'amount': amount,
      'paymentStatus': paymentStatus,
      'paymentDate': Timestamp.fromDate(paymentDate),
    };
  }
}
