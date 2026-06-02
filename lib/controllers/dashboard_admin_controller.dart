import 'package:get/get.dart';
import 'package:pdam_app/services/api_service.dart';

class DashboardAdminController extends GetxController {
  final ApiService _apiService = ApiService();

  // Stats
  final RxInt totalCustomer = 0.obs;
  final RxInt menungguVerifikasi = 0.obs;
  final RxInt jumlahLayanan = 0.obs;

  // Verifikasi pembayaran terbaru (dari /payments - yang belum verified)
  final RxList verifikasiTerbaru = [].obs;

  // Layanan aktif
  final RxList layananAktif = [].obs;

  // Loading states
  final RxBool isLoadingStats = false.obs;
  final RxBool isLoadingVerifikasi = false.obs;
  final RxBool isLoadingLayanan = false.obs;

  // Error
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    await Future.wait([
      fetchTotalCustomer(),
      fetchPembayaranBelumVerifikasi(),
      fetchJumlahLayanan(),
    ]);
  }

  /// Jumlah Customer
  Future<void> fetchTotalCustomer() async {
    try {
      isLoadingStats.value = true;
      final response = await _apiService.get('/customers');
      if (response['success'] == true) {
        totalCustomer.value = response['count'] ?? 0;
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat data customer: $e';
    } finally {
      isLoadingStats.value = false;
    }
  }

  /// Jumlah pembayaran belum diverifikasi
  Future<void> fetchPembayaranBelumVerifikasi() async {
    try {
      isLoadingVerifikasi.value = true;
      final response = await _apiService.get('/payments');
      if (response['success'] == true) {
        final List data = response['data'] ?? [];

        // Filter yang belum diverifikasi (verified: false)
        final belumVerifikasi =
            data.where((p) => p['verified'] == false).toList();

        menungguVerifikasi.value = belumVerifikasi.length;

        // Ambil 3 terbaru untuk ditampilkan di dashboard
        verifikasiTerbaru.value = belumVerifikasi.take(3).toList();
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat data pembayaran: $e';
    } finally {
      isLoadingVerifikasi.value = false;
    }
  }

  /// Jumlah Layanan
  Future<void> fetchJumlahLayanan() async {
    try {
      isLoadingLayanan.value = true;
      final response = await _apiService.get('/services');
      if (response['success'] == true) {
        jumlahLayanan.value = response['count'] ?? 0;

        // Simpan list layanan untuk ditampilkan di "Layanan Aktif"
        layananAktif.value = response['data'] ?? [];
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat data layanan: $e';
    } finally {
      isLoadingLayanan.value = false;
    }
  }

  Future<void> refreshData() async {
    errorMessage.value = '';
    await fetchDashboardData();
  }
}