// lib/views/kelola_layanan_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdam_app/constants/app_theme.dart';
import 'package:pdam_app/constants/app_routes.dart';
import 'package:pdam_app/controllers/layanan_controller.dart';
import 'package:pdam_app/models/layanan_model.dart';

class KelolaLayananScreen extends StatelessWidget {
  const KelolaLayananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LayananController controller = Get.put(LayananController());
    final currency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Kelola Layanan',
          style:
              TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: controller.loadLayanans,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.layananList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.water_drop_outlined,
                    size: 64, color: AppColors.textSecondary),
                const SizedBox(height: 12),
                const Text('Belum ada data layanan',
                    style:
                        TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: controller.loadLayanans,
                  child: const Text('Muat Ulang'),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.loadLayanans,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.layananList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final l = controller.layananList[i];
              return _LayananCard(
                  layanan: l,
                  currency: currency,
                  controller: controller);
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTambahDialog(controller),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: (i) {
          if (i == 0) Get.offAllNamed(AppRoutes.dashboardAdmin);
          if (i == 1) return;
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

  void _showTambahDialog(LayananController controller) {
    controller.nameCtrl.clear();
    controller.priceCtrl.clear();
    controller.minUsageCtrl.clear();
    controller.maxUsageCtrl.clear();
    Get.dialog(Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tambah Layanan',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: controller.nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Layanan',
                prefixIcon: Icon(Icons.water_drop_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga per m³ (Rp)',
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.minUsageCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Penggunaan Minimum (m³)',
                prefixIcon: Icon(Icons.arrow_downward),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.maxUsageCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Penggunaan Maksimum (m³)',
                prefixIcon: Icon(Icons.arrow_upward),
              ),
            ),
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
                  child: Obx(() => ElevatedButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : () {
                                Get.back();
                                controller.createLayanan();
                              },
                        child: const Text('Simpan'),
                      )),
                ),
              ],
            ),
          ],
        ),
      ),
    ));
  }
}

class _LayananCard extends StatelessWidget {
  final LayananModel layanan;
  final NumberFormat currency;
  final LayananController controller;

  const _LayananCard(
      {required this.layanan,
      required this.currency,
      required this.controller});

  @override
  Widget build(BuildContext context) {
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
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.water_drop_outlined,
                      color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        layanan.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${currency.format(layanan.price)} / m³',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'edit') {
                      _showEditDialog(layanan, controller);
                    } else if (v == 'delete') {
                      _showDeleteConfirm(layanan, controller);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: 'edit',
                        child: Row(children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ])),
                    const PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [
                          Icon(Icons.delete_outline,
                              size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Hapus',
                              style: TextStyle(color: Colors.red)),
                        ])),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            // Tampilkan min/max usage
            Row(
              children: [
                _InfoChip(
                  icon: Icons.arrow_downward,
                  text: 'Min: ${layanan.minUsage} m³',
                ),
                const SizedBox(width: 8),
                _InfoChip(
                  icon: Icons.arrow_upward,
                  text: 'Max: ${layanan.maxUsage} m³',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(LayananModel l, LayananController ctrl) {
    ctrl.nameCtrl.text = l.name;
    ctrl.priceCtrl.text = l.price.toString();
    ctrl.minUsageCtrl.text = l.minUsage.toString();
    ctrl.maxUsageCtrl.text = l.maxUsage.toString();
    Get.dialog(Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edit Layanan',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl.nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Layanan'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl.priceCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Harga per m³ (Rp)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl.minUsageCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Penggunaan Minimum (m³)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl.maxUsageCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Penggunaan Maksimum (m³)'),
            ),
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
                      ctrl.updateLayanan(l.id);
                    },
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ));
  }

  void _showDeleteConfirm(LayananModel l, LayananController ctrl) {
    Get.dialog(Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Colors.orange, size: 40),
            const SizedBox(height: 12),
            Text('Hapus layanan "${l.name}"?',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600)),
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
                      ctrl.deleteLayanan(l.id);
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red),
                    child: const Text('Hapus'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ));
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.primary)),
        ],
      ),
    );
  }
}