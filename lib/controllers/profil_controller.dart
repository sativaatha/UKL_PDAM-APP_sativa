// lib/controllers/profil_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/constants/app_routes.dart';
import 'package:pdam_app/services/auth_service.dart';

class ProfilController extends GetxController {
  final AuthService _authService = AuthService();

  final isLoading = false.obs;
  final name = ''.obs;
  final username = ''.obs;
  final phone = ''.obs;
  final role = ''.obs;
  final systemId = ''.obs;
  final joinDate = ''.obs;
  final address = ''.obs;

  // Change password
  final oldPasswordCtrl = TextEditingController();
  final newPasswordCtrl = TextEditingController();
  final isObscureOld = true.obs;
  final isObscureNew = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final r = prefs.getString(AppConstants.keyRole) ?? 'ADMIN';
      role.value = r;

      Map<String, dynamic> result;
      if (r == 'ADMIN') {
        result = await _authService.getAdminProfile();
      } else {
        result = await _authService.getCustomerProfile();
      }

      if (result['success'] == true) {
        final data = result['data'] ?? {};
        name.value = data['name'] ?? '';
        phone.value = data['phone'] ?? '';
        address.value = data['address'] ?? '';
        systemId.value = data['id']?.toString() ?? '';
        joinDate.value = _formatDate(data['createdAt'] ?? '');
        username.value = data['user']?['username'] ?? '';
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${months[dt.month]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  void showLogoutDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Anda yakin keluar dari\nakun Anda ?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Get.back();
                        await _doLogout();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A8A),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Logout',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Batalkan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _doLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken);
    await prefs.remove(AppConstants.keyRole);
    Get.offAllNamed(AppRoutes.login);
  }

  void showChangePasswordDialog() {
    oldPasswordCtrl.clear();
    newPasswordCtrl.clear();
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ganti Password',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              const Text('Password Lama',
                  style:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Obx(() => TextField(
                    controller: oldPasswordCtrl,
                    obscureText: isObscureOld.value,
                    decoration: InputDecoration(
                      hintText: 'Masukkan password lama',
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      suffixIcon: IconButton(
                        icon: Icon(isObscureOld.value
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () => isObscureOld.toggle(),
                      ),
                    ),
                  )),
              const SizedBox(height: 12),
              const Text('Password Baru',
                  style:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Obx(() => TextField(
                    controller: newPasswordCtrl,
                    obscureText: isObscureNew.value,
                    decoration: InputDecoration(
                      hintText: 'Masukkan password baru',
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      suffixIcon: IconButton(
                        icon: Icon(isObscureNew.value
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () => isObscureNew.toggle(),
                      ),
                    ),
                  )),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Get.snackbar('Info', 'Fitur ganti password belum tersedia',
                            snackPosition: SnackPosition.TOP);
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A)),
                      child: const Text('Simpan',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void onClose() {
    oldPasswordCtrl.dispose();
    newPasswordCtrl.dispose();
    super.onClose();
  }
}