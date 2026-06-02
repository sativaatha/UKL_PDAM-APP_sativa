// lib/controllers/layanan_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/services/api_service.dart';
import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/models/layanan_model.dart';

class LayananController extends GetxController {
  final ApiService _api = ApiService();

  final RxList<LayananModel> layananList = <LayananModel>[].obs;
  final RxBool isLoading = false.obs;

  // Form controllers
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();
  final TextEditingController minUsageCtrl = TextEditingController();
  final TextEditingController maxUsageCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadLayanans();
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    priceCtrl.dispose();
    minUsageCtrl.dispose();
    maxUsageCtrl.dispose();
    super.onClose();
  }

  Future<void> loadLayanans() async {
    try {
      isLoading.value = true;
      // ✅ pakai servicesEndpoint sesuai app_constants
      final response = await _api.get(AppConstants.servicesEndpoint);
      final data = response['data'];
      if (data != null && data is List) {
        layananList.value =
            data.map((e) => LayananModel.fromJson(e)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat layanan: $e',
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createLayanan() async {
    final name = nameCtrl.text.trim();
    final priceStr = priceCtrl.text.trim();
    final minStr = minUsageCtrl.text.trim();
    final maxStr = maxUsageCtrl.text.trim();

    if (name.isEmpty || priceStr.isEmpty || minStr.isEmpty || maxStr.isEmpty) {
      Get.snackbar('Peringatan', 'Semua field harus diisi');
      return;
    }

    try {
      isLoading.value = true;
      // ✅ POST /services
      await _api.post(AppConstants.servicesEndpoint, data: {
        'name': name,
        'price': priceStr,        // soal: string
        'min_usage': minStr,      // soal: string
        'max_usage': maxStr,      // soal: string
      });
      Get.snackbar('Berhasil', 'Layanan berhasil ditambahkan',
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800);
      await loadLayanans();
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan layanan: $e',
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateLayanan(int id) async {
    final name = nameCtrl.text.trim();
    final priceStr = priceCtrl.text.trim();
    final minStr = minUsageCtrl.text.trim();
    final maxStr = maxUsageCtrl.text.trim();

    if (name.isEmpty || priceStr.isEmpty || minStr.isEmpty || maxStr.isEmpty) {
      Get.snackbar('Peringatan', 'Semua field harus diisi');
      return;
    }

    try {
      isLoading.value = true;
      // ✅ PATCH /services/{id} sesuai soal (bukan PUT)
      await _api.patch('${AppConstants.servicesEndpoint}/$id', data: {
        'name': name,
        'price': priceStr,
        'min_usage': minStr,
        'max_usage': maxStr,
      });
      Get.snackbar('Berhasil', 'Layanan berhasil diupdate',
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800);
      await loadLayanans();
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengupdate layanan: $e',
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteLayanan(int id) async {
    try {
      isLoading.value = true;
      // ✅ DELETE /services/{id}
      await _api.delete('${AppConstants.servicesEndpoint}/$id');
      Get.snackbar('Berhasil', 'Layanan berhasil dihapus',
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800);
      await loadLayanans();
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus layanan: $e',
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800);
    } finally {
      isLoading.value = false;
    }
  }
}