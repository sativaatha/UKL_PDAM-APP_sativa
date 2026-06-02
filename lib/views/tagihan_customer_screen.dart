// lib/views/tagihan_customer_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdam_app/controllers/dashboard_customer_controller.dart';
import 'package:pdam_app/models/tagihan_model.dart';
import 'package:pdam_app/constants/app_theme.dart';
import 'package:pdam_app/constants/app_routes.dart';

class TagihanCustomerScreen extends StatelessWidget {
  const TagihanCustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardCustomerController controller =
        Get.find<DashboardCustomerController>();
    final currency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Riwayat Tagihan',
          style:
              TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoadingTagihan.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.tagihans.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long_outlined,
                    size: 64, color: AppColors.textSecondary),
                SizedBox(height: 12),
                Text('Belum ada riwayat tagihan',
                    style:
                        TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.tagihans.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final tagihan = controller.tagihans[i];
              return _TagihanCard(
                  tagihan: tagihan,
                  currency: currency,
                  controller: controller);
            },
          ),
        );
      }),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: (i) {
          if (i == 0) Get.offAllNamed(AppRoutes.dashboardCustomer);
          if (i == 1) return;
          if (i == 2) Get.offAllNamed(AppRoutes.profilCustomer);
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined), label: 'Tagihan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}

class _TagihanCard extends StatelessWidget {
  final TagihanModel tagihan;
  final NumberFormat currency;
  final DashboardCustomerController controller;

  const _TagihanCard(
      {required this.tagihan,
      required this.currency,
      required this.controller});

  @override
  Widget build(BuildContext context) {
    final bool isPaid = tagihan.paid; // pakai field .paid yang ada di model
    final statusColor = isPaid ? AppColors.success : AppColors.warning;
    final statusText = isPaid ? 'Lunas' : 'Belum Lunas';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.receipt_outlined,
                      color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${tagihan.monthName} ${tagihan.year}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Penggunaan: ${tagihan.usageValue} m³',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currency.format(tagihan.price),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                if (!isPaid)
                  ElevatedButton.icon(
                    onPressed: () => Get.toNamed(
                        AppRoutes.pembayaranCustomer,
                        arguments: tagihan),
                    icon: const Icon(Icons.payment, size: 16),
                    label: const Text('Bayar'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}