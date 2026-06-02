// lib/controllers/dashboard_customer_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/models/tagihan_model.dart';
import 'package:pdam_app/services/tagihan_service.dart';
import 'package:pdam_app/services/auth_service.dart';

class DashboardCustomerController extends GetxController {
  final TagihanService _tagihanService = TagihanService();
  final AuthService _authService = AuthService();

  final isLoadingProfile = false.obs;
  final isLoadingTagihan = false.obs;

  final customerName = ''.obs;
  final customerNumber = ''.obs;
  final serviceName = ''.obs;
  final tagihans = <TagihanModel>[].obs;

  int get totalBelumBayar =>
      tagihans.where((t) => !t.paid).length;

  int get totalTagihan =>
      tagihans.fold(0, (sum, t) => sum + t.price);

  int get totalSudahBayar =>
      tagihans.where((t) => t.paid).fold(0, (sum, t) => sum + t.price);

  List<TagihanModel> get riwayatTerbaru =>
      tagihans.take(5).toList();

  // Untuk grafik: 6 bulan terakhir
  List<Map<String, dynamic>> get grafikData {
    final sorted = [...tagihans]
      ..sort((a, b) {
        final aDate = DateTime(a.year, a.month);
        final bDate = DateTime(b.year, b.month);
        return aDate.compareTo(bDate);
      });
    final last6 = sorted.length > 6
        ? sorted.sublist(sorted.length - 6)
        : sorted;
    return last6.map((t) => {
          'label': _shortMonth(t.month),
          'value': t.price,
          'paid': t.paid,
        }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadProfile();
    loadTagihan();
  }

  Future<void> loadProfile() async {
    isLoadingProfile.value = true;
    try {
      final result = await _authService.getCustomerProfile();
      if (result['success'] == true) {
        final data = result['data'] ?? {};
        customerName.value = data['name'] ?? '';
        customerNumber.value = data['customer_number'] ?? '';
        serviceName.value = data['service']?['name'] ?? '';
      }
    } catch (_) {} finally {
      isLoadingProfile.value = false;
    }
  }

  Future<void> loadTagihan() async {
    isLoadingTagihan.value = true;
    try {
      tagihans.value = await _tagihanService.getTagihanMe();
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
    } finally {
      isLoadingTagihan.value = false;
    }
  }

  Future<void> refreshData() async {
    await Future.wait([loadProfile(), loadTagihan()]);
  }

  String _shortMonth(int month) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return months[month];
  }
}