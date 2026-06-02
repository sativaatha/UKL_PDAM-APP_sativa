import 'tagihan_model.dart';

class PembayaranModel {
  final int id;
  final int billId;
  final String paymentDate;
  final bool verified;
  final int totalAmount;
  final String paymentProof;
  final String ownerToken;
  final String createdAt;
  final String updatedAt;
  final TagihanModel? bill;

  PembayaranModel({
    required this.id,
    required this.billId,
    required this.paymentDate,
    required this.verified,
    required this.totalAmount,
    required this.paymentProof,
    required this.ownerToken,
    required this.createdAt,
    required this.updatedAt,
    this.bill,
  });

  factory PembayaranModel.fromJson(Map<String, dynamic> json) {
    return PembayaranModel(
      id: json['id'] ?? 0,
      billId: json['bill_id'] ?? 0,
      paymentDate: json['payment_date'] ?? '',
      verified: json['verified'] ?? false,
      totalAmount: json['total_amount'] ?? 0,
      paymentProof: json['payment_proof'] ?? '',
      ownerToken: json['owner_token'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      bill: json['bill'] != null ? TagihanModel.fromJson(json['bill']) : null,
    );
  }
}