// lib/views/register_customer_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/constants/app_theme.dart';
import 'package:pdam_app/models/layanan_model.dart';
import 'package:pdam_app/controllers/register_customer_controller.dart';

class RegisterCustomerScreen extends StatelessWidget {
  const RegisterCustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCustomerController controller =
        Get.put(RegisterCustomerController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Tambah Customer',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
            // Info card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Isi data berikut untuk mendaftarkan customer baru',
                      style: TextStyle(fontSize: 13, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Nama Lengkap
            _buildLabel('Nama Lengkap'),
            const SizedBox(height: 8),
            Obx(() => TextFormField(
                  controller: controller.nameController,
                  decoration: InputDecoration(
                    hintText: 'Masukkan nama lengkap',
                    prefixIcon: const Icon(Icons.person_outline),
                    errorText: controller.nameError.value.isEmpty
                        ? null
                        : controller.nameError.value,
                  ),
                )),
            const SizedBox(height: 16),

            // Nomor Pelanggan
            _buildLabel('Nomor Pelanggan'),
            const SizedBox(height: 8),
            Obx(() => TextFormField(
                  controller: controller.customerNumberController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Masukkan nomor pelanggan',
                    prefixIcon: const Icon(Icons.badge_outlined),
                    errorText: controller.customerNumberError.value.isEmpty
                        ? null
                        : controller.customerNumberError.value,
                  ),
                )),
            const SizedBox(height: 16),

            // Username
            _buildLabel('Username'),
            const SizedBox(height: 8),
            Obx(() => TextFormField(
                  controller: controller.usernameController,
                  decoration: InputDecoration(
                    hintText: 'Masukkan username',
                    prefixIcon: const Icon(Icons.account_circle_outlined),
                    errorText: controller.usernameError.value.isEmpty
                        ? null
                        : controller.usernameError.value,
                  ),
                )),
            const SizedBox(height: 16),

            // Nomor Telepon
            _buildLabel('Nomor Telepon'),
            const SizedBox(height: 8),
            Obx(() => TextFormField(
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    hintText: 'Masukkan nomor telepon',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    errorText: controller.phoneError.value.isEmpty
                        ? null
                        : controller.phoneError.value,
                  ),
                )),
            const SizedBox(height: 16),

            // Alamat
            _buildLabel('Alamat'),
            const SizedBox(height: 8),
            Obx(() => TextFormField(
                  controller: controller.addressController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Masukkan alamat lengkap',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Icon(Icons.location_on_outlined),
                    ),
                    errorText: controller.addressError.value.isEmpty
                        ? null
                        : controller.addressError.value,
                  ),
                )),
            const SizedBox(height: 16),

            // Password
            _buildLabel('Password'),
            const SizedBox(height: 8),
            Obx(() => TextFormField(
                  controller: controller.passwordController,
                  obscureText: controller.obscurePassword.value,
                  decoration: InputDecoration(
                    hintText: 'Masukkan password (min. 8 karakter)',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.obscurePassword.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: controller.toggleObscurePassword,
                    ),
                    errorText: controller.passwordError.value.isEmpty
                        ? null
                        : controller.passwordError.value,
                  ),
                )),
            const SizedBox(height: 16),

            // Paket Layanan
            _buildLabel('Paket Layanan Air'),
            const SizedBox(height: 8),
            Obx(() {
              if (controller.isLoadingLayanan.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              if (controller.layananList.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_outlined,
                          color: AppColors.warning, size: 18),
                      const SizedBox(width: 8),
                      const Text('Gagal memuat layanan',
                          style: TextStyle(color: AppColors.textSecondary)),
                      const Spacer(),
                      TextButton(
                        onPressed: controller.loadLayanan,
                        child: const Text('Muat ulang'),
                      ),
                    ],
                  ),
                );
              }
              return DropdownButtonFormField<LayananModel>(
                value: controller.selectedLayanan.value,
                decoration: const InputDecoration(
                  hintText: 'Pilih paket layanan',
                  prefixIcon: Icon(Icons.water_drop_outlined),
                ),
                items: controller.layananList.map((layanan) {
                  return DropdownMenuItem<LayananModel>(
                    value: layanan,
                    child: Text(layanan.name),
                  );
                }).toList(),
                onChanged: (val) => controller.selectedLayanan.value = val,
              );
            }),
            const SizedBox(height: 24),

            // Error message
            Obx(() {
              if (controller.errorMessage.value.isNotEmpty) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    controller.errorMessage.value,
                    style: const TextStyle(
                        color: AppColors.error, fontSize: 13),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            // Tombol Daftar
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
                        : const Text('Daftarkan Customer'),
                  ),
                )),
            const SizedBox(height: 32),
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