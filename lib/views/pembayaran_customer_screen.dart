// lib/views/pembayaran_customer_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdam_app/controllers/pembayaran_controller.dart';
import 'package:pdam_app/models/tagihan_model.dart';
import 'package:pdam_app/constants/app_theme.dart';

class PembayaranCustomerScreen extends StatelessWidget {
  const PembayaranCustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PembayaranController controller = Get.put(PembayaranController());
    final TagihanModel? tagihan = Get.arguments as TagihanModel?;
    final currency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Pembayaran',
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info tagihan
            if (tagihan != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Detail Tagihan',
                      style:
                          TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currency.format(tagihan.price),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Bulan: ${tagihan.monthName} ${tagihan.year}  •  Penggunaan: ${tagihan.usageValue} m³',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            const Text(
              'Upload Bukti Pembayaran',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload foto bukti transfer pembayaran kamu',
              style: TextStyle(
                  fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Upload area
            Obx(() {
              final file = controller.buktiPembayaran.value;
              return GestureDetector(
                onTap: () async {
                  final picker = ImagePicker();
                  final picked = await picker.pickImage(
                      source: ImageSource.gallery, imageQuality: 80);
                  if (picked != null) {
                    controller.buktiPembayaran.value =
                        File(picked.path);
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: file != null
                          ? AppColors.primary
                          : AppColors.border,
                      width: file != null ? 2 : 1,
                    ),
                  ),
                  child: file != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child:
                              Image.file(file, fit: BoxFit.cover),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.cloud_upload_outlined,
                                size: 48, color: AppColors.primary),
                            SizedBox(height: 12),
                            Text(
                              'Tap untuk pilih gambar',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'JPG, PNG, max 5MB',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                ),
              );
            }),
            const SizedBox(height: 12),

            // Hapus foto
            Obx(() {
              if (controller.buktiPembayaran.value != null) {
                return TextButton.icon(
                  onPressed: controller.clearBukti,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus & Pilih Ulang'),
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.error),
                );
              }
              return const SizedBox.shrink();
            }),

            const SizedBox(height: 24),

            // Error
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
                        color:
                            AppColors.error.withValues(alpha: 0.3)),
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

            // Tombol bayar
            Obx(() => SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: controller.isUploading.value ||
                            controller.buktiPembayaran.value == null
                        ? null
                        : () => controller
                            .uploadBuktiPembayaran(tagihan?.id),
                    icon: controller.isUploading.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send_outlined),
                    label: Text(controller.isUploading.value
                        ? 'Mengirim...'
                        : 'Kirim Pembayaran'),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}