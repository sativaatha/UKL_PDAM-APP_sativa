import 'admin_model.dart';
import 'customer_model.dart';
import 'layanan_model.dart';
import 'pembayaran_model.dart';

class TagihanModel {
  final int id;
  final int customerId;
  final int adminId;
  final int month;
  final int year;
  final String measurementNumber;
  final int usageValue;
  final int price;
  final int serviceId;
  final bool paid;
  final String ownerToken;
  final String createdAt;
  final String updatedAt;
  final LayananModel? service;
  final AdminModel? admin;
  final CustomerModel? customer;
  final PembayaranModel? payments;
  final int? amount;
  final bool? verifiedPayment;

  TagihanModel({
    required this.id,
    required this.customerId,
    required this.adminId,
    required this.month,
    required this.year,
    required this.measurementNumber,
    required this.usageValue,
    required this.price,
    required this.serviceId,
    required this.paid,
    required this.ownerToken,
    required this.createdAt,
    required this.updatedAt,
    this.service,
    this.admin,
    this.customer,
    this.payments,
    this.amount,
    this.verifiedPayment,
  });

  factory TagihanModel.fromJson(Map<String, dynamic> json) {
    return TagihanModel(
      id: json['id'] ?? 0,
      customerId: json['customer_id'] ?? 0,
      adminId: json['admin_id'] ?? 0,
      month: json['month'] ?? 0,
      year: json['year'] ?? 0,
      measurementNumber: json['measurement_number'] ?? '',
      usageValue: json['usage_value'] ?? 0,
      price: json['price'] ?? 0,
      serviceId: json['service_id'] ?? 0,
      paid: json['paid'] ?? false,
      ownerToken: json['owner_token'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      service: json['service'] != null
          ? LayananModel.fromJson(json['service'])
          : null,
      admin:
          json['admin'] != null ? AdminModel.fromJson(json['admin']) : null,
      customer: json['customer'] != null
          ? CustomerModel.fromJson(json['customer'])
          : null,
      payments: json['payments'] != null
          ? PembayaranModel.fromJson(json['payments'])
          : null,
      amount: json['amount'],
      verifiedPayment: json['verified_payment'],
    );
  }

  String get monthName {
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[month];
  }
}