// lib/controllers/register_customer_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/models/layanan_model.dart';
import 'package:pdam_app/services/auth_service.dart';
import 'package:pdam_app/services/api_service.dart';
import 'package:pdam_app/constants/app_constants.dart';

class RegisterCustomerController extends GetxController {
  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();

  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final passwordController = TextEditingController();
  final customerNumberController = TextEditingController();

  final nameError = ''.obs;
  final usernameError = ''.obs;
  final phoneError = ''.obs;
  final addressError = ''.obs;
  final passwordError = ''.obs;
  final customerNumberError = ''.obs;
  final errorMessage = ''.obs;

  final obscurePassword = true.obs;
  RxBool get isObscure => obscurePassword;
  final isLoading = false.obs;
  final isLoadingLayanan = false.obs;

  final layananList = <LayananModel>[].obs;
  final selectedLayanan = Rxn<LayananModel>();

  void toggleObscurePassword() => obscurePassword.toggle();

  @override
  void onInit() {
    super.onInit();
    loadLayanan();
  }

  Future<void> loadLayanan() async {
    isLoadingLayanan.value = true;
    try {
      final response = await _apiService.get(AppConstants.servicesEndpoint);
      // coba key 'data' atau 'services'
      final raw = response['data'] ?? response['services'];
      if (raw != null && raw is List) {
        final list = raw.map((e) => LayananModel.fromJson(e)).toList();
        layananList.assignAll(list);
        if (list.isNotEmpty) {
          selectedLayanan.value = list.first;
        }
      }
    } catch (e) {
      layananList.clear();
    } finally {
      isLoadingLayanan.value = false;
    }
  }

  bool _validate() {
    bool valid = true;
    nameError.value = '';
    usernameError.value = '';
    phoneError.value = '';
    addressError.value = '';
    passwordError.value = '';
    customerNumberError.value = '';
    errorMessage.value = '';

    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Nama tidak boleh kosong';
      valid = false;
    }
    if (customerNumberController.text.trim().isEmpty) {
      customerNumberError.value = 'Nomor pelanggan tidak boleh kosong';
      valid = false;
    }
    if (usernameController.text.trim().isEmpty) {
      usernameError.value = 'Username tidak boleh kosong';
      valid = false;
    }
    if (phoneController.text.trim().isEmpty) {
      phoneError.value = 'Nomor telepon tidak boleh kosong';
      valid = false;
    }
    if (addressController.text.trim().isEmpty) {
      addressError.value = 'Alamat tidak boleh kosong';
      valid = false;
    }
    if (passwordController.text.length < 8) {
      passwordError.value = 'Password minimal 8 karakter';
      valid = false;
    }
    if (selectedLayanan.value == null) {
      errorMessage.value = 'Pilih paket layanan terlebih dahulu';
      valid = false;
    }
    return valid;
  }

  Future<void> register() async {
    if (!_validate()) return;

    isLoading.value = true;
    try {
      final result = await _authService.registerCustomer(
        username: usernameController.text.trim(),
        password: passwordController.text,
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        customerNumber: customerNumberController.text.trim(),
        serviceId: selectedLayanan.value!.id,
      );

      if (result['success'] == true) {
        Get.back(); // kembali ke kelola customer
        Get.snackbar(
          'Berhasil',
          'Customer berhasil didaftarkan!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        errorMessage.value =
            result['message'] ?? 'Terjadi kesalahan saat mendaftar';
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan. Silakan coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    usernameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    passwordController.dispose();
    customerNumberController.dispose();
    super.onClose();
  }
}