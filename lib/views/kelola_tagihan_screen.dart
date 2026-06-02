// lib/views/kelola_tagihan_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdam_app/constants/app_theme.dart';
import 'package:pdam_app/constants/app_routes.dart';
import 'package:pdam_app/controllers/tagihan_controller.dart';
import 'package:pdam_app/models/tagihan_model.dart';

class KelolaTagihanScreen extends StatelessWidget {
  const KelolaTagihanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TagihanController controller = Get.put(TagihanController());
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Kelola Tagihan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: controller.loadTagihan, // ✅ nama method yang benar
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              onChanged: (v) => controller.searchQuery.value = v,
              decoration: InputDecoration(
                hintText: 'Cari tagihan...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF0F4FF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final tagihans = controller.filteredTagihans;

              if (tagihans.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.receipt_long_outlined,
                          size: 64, color: AppColors.textSecondary),
                      const SizedBox(height: 12),
                      const Text('Belum ada data tagihan',
                          style: TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: controller.loadTagihan, // ✅
                        child: const Text('Muat Ulang'),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.loadTagihan, // ✅
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: tagihans.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final t = tagihans[i];
                    return _TagihanCard(
                        tagihan: t,
                        currency: currency,
                        controller: controller);
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => controller.showTambahDialog(), // ✅ pakai method di controller
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (i) {
          if (i == 0) Get.offAllNamed(AppRoutes.dashboardAdmin);
          if (i == 1) Get.offAllNamed(AppRoutes.kelolaLayanan);
          if (i == 2) Get.offAllNamed(AppRoutes.kelolaCustomer);
          if (i == 3) Get.offAllNamed(AppRoutes.profilAdmin);
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.water_drop_outlined), label: 'Layanan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.people_outline), label: 'Customer'),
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
  final TagihanController controller;

  const _TagihanCard(
      {required this.tagihan,
      required this.currency,
      required this.controller});

  @override
  Widget build(BuildContext context) {
    final bool isPaid = tagihan.paid;
    final statusColor = isPaid ? AppColors.success : AppColors.warning;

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
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isPaid
                        ? Icons.check_circle_outline
                        : Icons.pending_outlined,
                    color: statusColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tagihan.customer?.name ??
                            'Customer #${tagihan.customerId}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${tagihan.monthName} ${tagihan.year}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isPaid ? 'Lunas' : 'Belum',
                    style: TextStyle(
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currency.format(tagihan.price),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'Pemakaian: ${tagihan.usageValue} m³',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () =>
                          controller.showEditDialog(tagihan), // ✅
                      icon: const Icon(Icons.edit_outlined,
                          color: AppColors.primary, size: 20),
                    ),
                    IconButton(
                      onPressed: () =>
                          controller.confirmDelete(tagihan), // ✅
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.error, size: 20),
                    ),
                  ],
                ),
              ],
            ),
            // Tombol verify pembayaran jika ada payment & belum verified
            if (!isPaid && tagihan.payments != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => controller.confirmVerify(
                          tagihan.payments!.id, false),
                      icon: const Icon(Icons.close, size: 16,
                          color: Colors.red),
                      label: const Text('Tolak',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => controller.confirmVerify(
                          tagihan.payments!.id, true),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Terima'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}