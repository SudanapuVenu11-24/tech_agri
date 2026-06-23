import 'package:cloud_firestore/cloud_firestore.dart';

class DroneRequestModel {
  final String requestId;
  final String userId;
  final String farmerName;
  final String village;
  final String cropType;
  final double landArea;
  final DateTime preferredDate;
  final String status; // Pending, Assigned, Completed, Cancelled

  DroneRequestModel({
    required this.requestId,
    required this.userId,
    required this.farmerName,
    required this.village,
    required this.cropType,
    required this.landArea,
    required this.preferredDate,
    this.status = 'Pending',
  });

  factory DroneRequestModel.fromMap(Map<String, dynamic> map) {
    return DroneRequestModel(
      requestId: map['requestId'] ?? '',
      userId: map['userId'] ?? '',
      farmerName: map['farmerName'] ?? '',
      village: map['village'] ?? '',
      cropType: map['cropType'] ?? '',
      landArea: (map['landArea'] ?? 0.0).toDouble(),
      preferredDate: (map['preferredDate'] as Timestamp).toDate(),
      status: map['status'] ?? 'Pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'userId': userId,
      'farmerName': farmerName,
      'village': village,
      'cropType': cropType,
      'landArea': landArea,
      'preferredDate': Timestamp.fromDate(preferredDate),
      'status': status,
    };
  }
}
