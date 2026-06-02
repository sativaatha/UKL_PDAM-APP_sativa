// lib/services/tagihan_service.dart
import 'package:dio/dio.dart';
import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/models/tagihan_model.dart';
import 'package:pdam_app/services/api_service.dart';

class TagihanService {
  final ApiService _api = ApiService();

  // GET semua tagihan (admin)
  Future<List<TagihanModel>> getTagihan() async {
    final response = await _api.get(AppConstants.billsEndpoint);
    if (response['success'] == true) {
      final List data = response['data'] ?? [];
      return data.map((e) => TagihanModel.fromJson(e)).toList();
    }
    throw Exception(response['message'] ?? 'Gagal memuat tagihan');
  }

  // GET tagihan by customer (customer)
  Future<List<TagihanModel>> getTagihanMe() async {
    final response = await _api.get('${AppConstants.billsEndpoint}/me');
    if (response['success'] == true) {
      final List data = response['data'] ?? [];
      return data.map((e) => TagihanModel.fromJson(e)).toList();
    }
    throw Exception(response['message'] ?? 'Gagal memuat tagihan');
  }

  // CREATE tagihan (admin)
  Future<TagihanModel> createTagihan({
    required int customerId,
    required int month,
    required int year,
    required String measurementNumber,
    required int usageValue,
  }) async {
    final response = await _api.post(
      AppConstants.billsEndpoint,
      data: {
        'customer_id': customerId,
        'month': month,
        'year': year,
        'measurement_number': measurementNumber,
        'usage_value': usageValue,
      },
    );
    if (response['success'] == true) {
      return TagihanModel.fromJson(response['data']);
    }
    throw Exception(response['message'] ?? 'Gagal membuat tagihan');
  }

  // UPDATE tagihan (admin)
  Future<TagihanModel> updateTagihan(
    int id, {
    required int month,
    required int year,
    required String measurementNumber,
    required int usageValue,
  }) async {
    final response = await _api.patch(
      '${AppConstants.billsEndpoint}/$id',
      data: {
        'month': month,
        'year': year,
        'measurement_number': measurementNumber,
        'usage_value': usageValue,
      },
    );
    if (response['success'] == true) {
      return TagihanModel.fromJson(response['data']);
    }
    throw Exception(response['message'] ?? 'Gagal mengupdate tagihan');
  }

  // DELETE tagihan (admin)
  Future<void> deleteTagihan(int id) async {
    final response =
        await _api.delete('${AppConstants.billsEndpoint}/$id');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal menghapus tagihan');
    }
  }

  // VERIFY ACCEPTED (admin)
  Future<void> verifyPayment(int paymentId) async {
    final response = await _api
        .patch('${AppConstants.paymentsEndpoint}/$paymentId');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal verifikasi');
    }
  }

  // VERIFY REJECTED (admin)
  Future<void> rejectPayment(int paymentId) async {
    final response = await _api
        .delete('${AppConstants.paymentsEndpoint}/$paymentId');
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal menolak pembayaran');
    }
  }

  // CREATE pembayaran (customer - multipart)
  Future<void> createPembayaran({
    required int billId,
    required String filePath,
    required String fileName,
  }) async {
    final formData = FormData.fromMap({
      'bill_id': billId,
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });
    final response = await _api.postMultipart(
      AppConstants.paymentsEndpoint,
      formData: formData,
    );
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal membayar tagihan');
    }
  }

  // GET pembayaran saya (customer)
  Future<List<Map<String, dynamic>>> getPembayaranMe() async {
    final response =
        await _api.get('${AppConstants.paymentsEndpoint}/me');
    if (response['success'] == true) {
      final List data = response['data'] ?? [];
      return data.cast<Map<String, dynamic>>();
    }
    throw Exception(response['message'] ?? 'Gagal memuat pembayaran');
  }
}