// lib/controllers/customer_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/models/customer_model.dart';
import 'package:pdam_app/models/layanan_model.dart';
import 'package:pdam_app/services/customer_service.dart';
import 'package:pdam_app/services/layanan_service.dart';

class CustomerController extends GetxController {
  final CustomerService _customerService = CustomerService();
  final LayananService _layananService = LayananService();

  // ─── STATE ───
  final RxList<CustomerModel> customers = <CustomerModel>[].obs;
  final RxList<CustomerModel> filteredCustomers = <CustomerModel>[].obs;
  final RxList<LayananModel> layananList = <LayananModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  // ─── FORM CONTROLLERS ───
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final Rx<LayananModel?> selectedLayanan = Rx<LayananModel?>(null);

  @override
  void onInit() {
    super.onInit();
    loadData();
    ever(searchQuery, (_) => _filterCustomers());
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  // ─── LOAD DATA ───
  Future<void> loadData() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _customerService.getCustomers(),
        _layananService.getLayanan(),
      ]);
      customers.value = results[0] as List<CustomerModel>;
      layananList.value = results[1] as List<LayananModel>;
      filteredCustomers.value = customers;
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ─── FILTER / SEARCH ───
  void _filterCustomers() {
    if (searchQuery.value.isEmpty) {
      filteredCustomers.value = customers;
    } else {
      final q = searchQuery.value.toLowerCase();
      filteredCustomers.value = customers.where((c) {
        return c.name.toLowerCase().contains(q) ||
            c.customerNumber.toLowerCase().contains(q) ||
            c.phone.contains(q);
      }).toList();
    }
  }

  void onSearch(String query) => searchQuery.value = query;

  // ─── RESET FORM ───
  void resetForm() {
    nameController.clear();
    phoneController.clear();
    addressController.clear();
    usernameController.clear();
    passwordController.clear();
    selectedLayanan.value = null;
  }

  // ─── FILL FORM UNTUK EDIT ───
  void fillForm(CustomerModel customer) {
    nameController.text = customer.name;
    phoneController.text = customer.phone;
    addressController.text = customer.address;
    usernameController.text = customer.user?.username ?? '';
    passwordController.clear();
    selectedLayanan.value = layananList.firstWhereOrNull(
      (l) => l.id == customer.serviceId,
    );
  }

  // ─── TAMBAH CUSTOMER ───
  Future<void> tambahCustomer() async {
    if (!_validateForm()) return;
    isLoading.value = true;
    try {
      final res = await _customerService.createCustomer(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        serviceId: selectedLayanan.value!.id,
        username: usernameController.text.trim(),
        password: passwordController.text,
      );
      if (res['success'] == true) {
        Get.back();
        resetForm();
        await loadData();
        Get.snackbar(
          'Berhasil',
          'Customer berhasil ditambahkan',
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          'Gagal',
          res['message'] ?? 'Gagal menambahkan customer',
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceAll('Exception: ', ''),
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800,
          snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  // ─── EDIT CUSTOMER ───
  Future<void> editCustomer(int id) async {
    isLoading.value = true;
    try {
      final res = await _customerService.updateCustomer(
        id: id,
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        serviceId: selectedLayanan.value?.id,
      );
      if (res['success'] == true) {
        Get.back();
        resetForm();
        await loadData();
        Get.snackbar(
          'Berhasil',
          'Data customer berhasil diperbarui',
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar('Gagal', res['message'] ?? 'Gagal memperbarui customer',
            backgroundColor: Colors.red.shade100,
            colorText: Colors.red.shade800,
            snackPosition: SnackPosition.TOP);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceAll('Exception: ', ''),
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800,
          snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  // ─── HAPUS CUSTOMER ───
  Future<void> hapusCustomer(int id) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Customer'),
        content: const Text('Yakin ingin menghapus customer ini?'),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Get.back(result: true),
              child:
                  const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) return;

    isLoading.value = true;
    try {
      final res = await _customerService.deleteCustomer(id);
      if (res['success'] == true) {
        await loadData();
        Get.snackbar('Berhasil', 'Customer berhasil dihapus',
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade800,
            snackPosition: SnackPosition.TOP);
      } else {
        Get.snackbar('Gagal', res['message'] ?? 'Gagal menghapus customer',
            backgroundColor: Colors.red.shade100,
            colorText: Colors.red.shade800,
            snackPosition: SnackPosition.TOP);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceAll('Exception: ', ''),
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800,
          snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  // ─── VALIDASI ───
  bool _validateForm() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Validasi', 'Nama wajib diisi',
          snackPosition: SnackPosition.TOP);
      return false;
    }
    if (phoneController.text.trim().isEmpty) {
      Get.snackbar('Validasi', 'Nomor telepon wajib diisi',
          snackPosition: SnackPosition.TOP);
      return false;
    }
    if (addressController.text.trim().isEmpty) {
      Get.snackbar('Validasi', 'Alamat wajib diisi',
          snackPosition: SnackPosition.TOP);
      return false;
    }
    if (selectedLayanan.value == null) {
      Get.snackbar('Validasi', 'Pilih paket layanan',
          snackPosition: SnackPosition.TOP);
      return false;
    }
    if (usernameController.text.trim().isEmpty) {
      Get.snackbar('Validasi', 'Username wajib diisi',
          snackPosition: SnackPosition.TOP);
      return false;
    }
    if (passwordController.text.isEmpty) {
      Get.snackbar('Validasi', 'Password wajib diisi',
          snackPosition: SnackPosition.TOP);
      return false;
    }
    return true;
  }
}