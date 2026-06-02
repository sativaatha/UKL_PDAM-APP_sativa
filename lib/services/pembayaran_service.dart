// lib/services/pembayaran_service.dart
import 'package:dio/dio.dart';
import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/models/pembayaran_model.dart';
import 'package:pdam_app/services/api_service.dart';

class PembayaranService {
  final ApiService _api = ApiService();

  // GET all payments
  Future<List<PembayaranModel>> getPembayaran() async {
    final response = await _api.get(AppConstants.paymentsEndpoint);
    if (response['success'] == true || response['data'] != null) {
      final List data = response['data'] ?? [];
      return data.map((e) => PembayaranModel.fromJson(e)).toList();
    }
    throw Exception(response['message'] ?? 'Gagal mengambil data pembayaran');
  }

  // GET payment by id
  Future<PembayaranModel> getPembayaranById(int id) async {
    final response =
        await _api.get('${AppConstants.paymentsEndpoint}/$id');
    if (response['success'] == true || response['data'] != null) {
      return PembayaranModel.fromJson(response['data']);
    }
    throw Exception(response['message'] ?? 'Gagal mengambil data pembayaran');
  }

  // GET payments by bill id
  Future<List<PembayaranModel>> getPembayaranByBill(int billId) async {
    final response = await _api.get(
      AppConstants.paymentsEndpoint,
      queryParams: {'bill_id': billId},
    );
    if (response['success'] == true || response['data'] != null) {
      final List data = response['data'] ?? [];
      return data.map((e) => PembayaranModel.fromJson(e)).toList();
    }
    throw Exception(response['message'] ?? 'Gagal mengambil data pembayaran');
  }

  // POST create pembayaran dengan upload bukti
  Future<Map<String, dynamic>> createPembayaran({
    required int billId,
    required int totalAmount,
    required String paymentDate,
    required String filePath,
    required String fileName,
  }) async {
    final formData = FormData.fromMap({
      'bill_id': billId,
      'total_amount': totalAmount,
      'payment_date': paymentDate,
      'payment_proof': await MultipartFile.fromFile(
        filePath,
        filename: fileName,
      ),
    });

    final response = await _api.postMultipart(
      AppConstants.paymentsEndpoint,
      formData: formData,
    );
    return response;
  }

  // PATCH verifikasi pembayaran (admin)
  Future<Map<String, dynamic>> verifikasiPembayaran({
    required int id,
    required bool verified,
  }) async {
    final response = await _api.patch(
      '${AppConstants.paymentsEndpoint}/$id',
      data: {'verified': verified},
    );
    return response;
  }

  // DELETE pembayaran
  Future<Map<String, dynamic>> deletePembayaran(int id) async {
    final response =
        await _api.delete('${AppConstants.paymentsEndpoint}/$id');
    return response;
  }
}