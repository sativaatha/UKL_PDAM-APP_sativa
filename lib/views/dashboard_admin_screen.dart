// lib/views/dashboard_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdam_app/controllers/dashboard_admin_controller.dart';
import 'package:pdam_app/constants/app_theme.dart';
import 'package:pdam_app/constants/app_routes.dart';

class DashboardAdminScreen extends StatelessWidget {
  const DashboardAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardAdminController controller =
        Get.put(DashboardAdminController());
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: Column(
          children: [
            // ── AppBar custom biru ──
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 40,
                      height: 40,
                      color: Colors.white,
                      child: Image.asset(
                        'assets/logo_pdam.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.water_drop,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dashboard Admin',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'PDAM - Perusahaan Daerah Air Minum',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: controller.refreshData,
                    icon: const Icon(Icons.refresh, color: Colors.white),
                  ),
                ],
              ),
            ),

            // ── Body scrollable ──
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.refreshData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Statistik Cards
                      const Text(
                        'Statistik',
                        style: AppTextStyles.heading3,
                      ),
                      const SizedBox(height: 12),
                      Obx(() => Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  icon: Icons.people_outline,
                                  label: 'Total Customer',
                                  value: controller.isLoadingStats.value
                                      ? '...'
                                      : '${controller.totalCustomer.value}',
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  icon: Icons.pending_outlined,
                                  label: 'Menunggu Verifikasi',
                                  value: controller.isLoadingVerifikasi.value
                                      ? '...'
                                      : '${controller.menungguVerifikasi.value}',
                                  color: AppColors.warning,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  icon: Icons.water_drop_outlined,
                                  label: 'Layanan',
                                  value: controller.isLoadingLayanan.value
                                      ? '...'
                                      : '${controller.jumlahLayanan.value}',
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          )),
                      const SizedBox(height: 24),

                      // Menu Kelola
                      const Text(
                        'Menu Kelola',
                        style: AppTextStyles.heading3,
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.3,
                        children: [
                          _MenuCard(
                            icon: Icons.people_alt_outlined,
                            label: 'Kelola Customer',
                            onTap: () =>
                                Get.toNamed(AppRoutes.kelolaCustomer),
                          ),
                          _MenuCard(
                            icon: Icons.water_drop_outlined,
                            label: 'Kelola Layanan',
                            onTap: () =>
                                Get.toNamed(AppRoutes.kelolaLayanan),
                          ),
                          _MenuCard(
                            icon: Icons.receipt_long_outlined,
                            label: 'Kelola Tagihan',
                            onTap: () =>
                                Get.toNamed(AppRoutes.kelolaTagihan),
                          ),
                          _MenuCard(
                            icon: Icons.person_outline,
                            label: 'Profil Admin',
                            onTap: () =>
                                Get.toNamed(AppRoutes.profilAdmin),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Verifikasi Pembayaran Terbaru
                      const Text(
                        'Pembayaran Menunggu Verifikasi',
                        style: AppTextStyles.heading3,
                      ),
                      const SizedBox(height: 12),
                      Obx(() {
                        if (controller.isLoadingVerifikasi.value) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (controller.verifikasiTerbaru.isEmpty) {
                          return _EmptyCard(
                              message: 'Tidak ada pembayaran yang menunggu verifikasi');
                        }
                        return Column(
                          children: controller.verifikasiTerbaru
                              .map((p) => _VerifikasiCard(
                                    pembayaran: p,
                                    currency: currency,
                                  ))
                              .toList(),
                        );
                      }),
                      const SizedBox(height: 24),

                      // Layanan Aktif
                      const Text(
                        'Layanan Aktif',
                        style: AppTextStyles.heading3,
                      ),
                      const SizedBox(height: 12),
                      Obx(() {
                        if (controller.isLoadingLayanan.value) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (controller.layananAktif.isEmpty) {
                          return _EmptyCard(message: 'Belum ada layanan');
                        }
                        return Column(
                          children: controller.layananAktif
                              .map((l) => _LayananCard(
                                    layanan: l,
                                    currency: currency,
                                  ))
                              .toList(),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom nav
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (i) {
          if (i == 0) return;
          if (i == 1) Get.offAllNamed(AppRoutes.kelolaCustomer);
          if (i == 2) Get.offAllNamed(AppRoutes.kelolaLayanan);
          if (i == 3) Get.offAllNamed(AppRoutes.profilAdmin);
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.people_outline), label: 'Customer'),
          BottomNavigationBarItem(
              icon: Icon(Icons.water_drop_outlined), label: 'Layanan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuCard(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 28),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerifikasiCard extends StatelessWidget {
  final dynamic pembayaran;
  final NumberFormat currency;
  const _VerifikasiCard({required this.pembayaran, required this.currency});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.pending_outlined,
                color: AppColors.warning, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ID Pembayaran: ${pembayaran['id'] ?? '-'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Menunggu verifikasi',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Pending',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LayananCard extends StatelessWidget {
  final dynamic layanan;
  final NumberFormat currency;
  const _LayananCard({required this.layanan, required this.currency});

  @override
  Widget build(BuildContext context) {
    final price = layanan['price'] ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.water_drop_outlined,
                color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              layanan['name'] ?? '-',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            currency.format(price),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String message;
  const _EmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
      ),
    );
  }
}