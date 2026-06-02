import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/constants/app_routes.dart';
import 'package:pdam_app/services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final selectedRole = 'ADMIN'.obs;
  final isObscure = true.obs;
  final rememberMe = false.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedCredentials();
  }

  void _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool(AppConstants.keyRememberMe) ?? false;
    if (saved) {
      usernameController.text = prefs.getString(AppConstants.keyUsername) ?? '';
      selectedRole.value = prefs.getString(AppConstants.keyRole) ?? 'ADMIN';
      rememberMe.value = true;
    }
  }

  void login() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'Peringatan',
        'Username dan Password tidak boleh kosong',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    // Show remember me dialog if checked
    if (rememberMe.value) {
      _showRememberMeDialog();
      return;
    }

    await _doLogin();
  }

  void _showRememberMeDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Klik "Ingat saya" untuk\nmelanjutkan proses anda',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Get.back();
                    await _doLogin();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Lanjutkan',
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _doLogin() async {
    isLoading.value = true;
    try {
      final result = await _authService.login(
        username: usernameController.text.trim(),
        password: passwordController.text,
      );

      if (result['success'] == true) {
        final token = result['token'] as String;
        final role = result['role'] as String;

        // Save to prefs
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyToken, token);
        await prefs.setString(AppConstants.keyRole, role);

        if (rememberMe.value) {
          await prefs.setBool(AppConstants.keyRememberMe, true);
          await prefs.setString(
              AppConstants.keyUsername, usernameController.text.trim());
        } else {
          await prefs.setBool(AppConstants.keyRememberMe, false);
        }

        // Navigate based on role
        if (role == 'ADMIN') {
          Get.offAllNamed(AppRoutes.dashboardAdmin);
        } else {
          Get.offAllNamed(AppRoutes.dashboardCustomer);
        }
      } else {
        Get.snackbar(
          'Login Gagal',
          result['message'] ?? 'Username atau Password salah',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan. Silakan coba lagi.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}