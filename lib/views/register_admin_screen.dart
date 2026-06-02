// lib/views/register_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/constants/app_theme.dart';
import 'package:pdam_app/constants/app_routes.dart';
import 'package:pdam_app/controllers/register_admin_controller.dart';

class RegisterAdminScreen extends StatelessWidget {
  const RegisterAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterAdminController controller =
        Get.put(RegisterAdminController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Daftar Admin',
          style:
              TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.admin_panel_settings,
                        color: AppColors.primary, size: 40),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Buat Akun Admin',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Nama
            _buildLabel('Nama Lengkap'),
            const SizedBox(height: 8),
            TextField(
              controller: controller.nameController,
              decoration: const InputDecoration(
                hintText: 'Masukkan nama lengkap',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),

            // Username
            _buildLabel('Username'),
            const SizedBox(height: 8),
            TextField(
              controller: controller.usernameController,
              decoration: const InputDecoration(
                hintText: 'Masukkan username',
                prefixIcon: Icon(Icons.account_circle_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // Phone
            _buildLabel('Nomor Telepon'),
            const SizedBox(height: 8),
            TextField(
              controller: controller.phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: 'Masukkan nomor telepon',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // Password
            _buildLabel('Password'),
            const SizedBox(height: 8),
            Obx(() => TextField(
                  controller: controller.passwordController,
                  obscureText: controller.isObscure.value,
                  decoration: InputDecoration(
                    hintText: 'Masukkan password (min. 8 karakter)',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isObscure.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => controller.isObscure.toggle(),
                    ),
                  ),
                )),
            const SizedBox(height: 16),

            // Agree terms
            Obx(() => Row(
                  children: [
                    Checkbox(
                      value: controller.agreeTerms.value,
                      onChanged: (v) =>
                          controller.agreeTerms.value = v ?? false,
                      activeColor: AppColors.primary,
                    ),
                    const Expanded(
                      child: Text(
                        'Saya menyetujui syarat dan ketentuan yang berlaku',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                )),
            const SizedBox(height: 24),

            // Tombol daftar
            Obx(() => SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.register,
                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Daftar'),
                  ),
                )),
            const SizedBox(height: 16),

            Center(
              child: TextButton(
                onPressed: () => Get.offNamed(AppRoutes.login),
                child: const Text.rich(
                  TextSpan(
                    text: 'Sudah punya akun? ',
                    style: TextStyle(color: AppColors.textSecondary),
                    children: [
                      TextSpan(
                        text: 'Masuk',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    );
  }
}