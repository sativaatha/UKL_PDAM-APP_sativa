// lib/controllers/register_admin_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/constants/app_routes.dart';
import 'package:pdam_app/services/auth_service.dart';

class RegisterAdminController extends GetxController {
  final AuthService _authService = AuthService();

  final usernameController = TextEditingController();
  final phoneController = TextEditingController();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();

  final isObscure = true.obs;
  final agreeTerms = false.obs;
  final isLoading = false.obs;

  void register() async {
    if (usernameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        nameController.text.isEmpty ||
        passwordController.text.isEmpty) {
      Get.snackbar('Peringatan', 'Semua field harus diisi',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
      return;
    }

    if (passwordController.text.length < 8) {
      Get.snackbar('Peringatan', 'Password minimal 8 karakter',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
      return;
    }

    if (!agreeTerms.value) {
      Get.snackbar('Peringatan', 'Anda harus menyetujui syarat dan ketentuan',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
      return;
    }

    isLoading.value = true;
    try {
      final result = await _authService.registerAdmin(
        username: usernameController.text.trim(),
        password: passwordController.text,
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
      );

      if (result['success'] == true) {
        Get.snackbar('Berhasil', 'Akun admin berhasil dibuat! Silakan login.',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP);
        Get.offNamed(AppRoutes.login);
      } else {
        Get.snackbar('Registrasi Gagal', result['message'] ?? 'Terjadi kesalahan',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP);
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan. Silakan coba lagi.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    phoneController.dispose();
    nameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}