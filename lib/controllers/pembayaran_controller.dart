// lib/controllers/pembayaran_controller.dart
import 'dart:io';
import 'package:dio/dio.dart';
// hide FormData & MultipartFile dari get agar tidak ambiguous
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:flutter/material.dart';
import 'package:pdam_app/constants/app_routes.dart';
import 'package:pdam_app/services/api_service.dart';
import 'package:pdam_app/constants/app_constants.dart';

class PembayaranController extends GetxController {
  final ApiService _apiService = ApiService();

  final buktiPembayaran = Rxn<File>();
  final isUploading = false.obs;
  final errorMessage = ''.obs;

  void clearBukti() => buktiPembayaran.value = null;

  Future<void> uploadBuktiPembayaran(int? tagihanId) async {
    if (tagihanId == null) {
      errorMessage.value = 'ID tagihan tidak ditemukan';
      return;
    }
    if (buktiPembayaran.value == null) {
      errorMessage.value = 'Pilih bukti pembayaran terlebih dahulu';
      return;
    }

    isUploading.value = true;
    errorMessage.value = '';

    try {
      final file = buktiPembayaran.value!;
      final fileName = file.path.split('/').last;

      // ✅ FormData & MultipartFile dari dio (get sudah di-hide)
      final formData = FormData.fromMap({
        'bill_id': tagihanId,
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
      });

      final result = await _apiService.postMultipart(
        AppConstants.paymentsEndpoint,
        formData: formData,
      );

      if (result['success'] == true) {
        Get.snackbar(
          'Berhasil',
          'Bukti pembayaran berhasil dikirim. Menunggu verifikasi admin.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 3),
        );
        buktiPembayaran.value = null;
        Get.offAllNamed(AppRoutes.dashboardCustomer);
      } else {
        errorMessage.value =
            result['message'] ?? 'Gagal mengirim bukti pembayaran';
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan. Silakan coba lagi.';
    } finally {
      isUploading.value = false;
    }
  }

  @override
  void onClose() {
    buktiPembayaran.value = null;
    super.onClose();
  }
}