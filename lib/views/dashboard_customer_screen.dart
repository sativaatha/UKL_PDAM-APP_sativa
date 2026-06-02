// lib/views/dashboard_customer_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdam_app/controllers/dashboard_customer_controller.dart';
import 'package:pdam_app/models/tagihan_model.dart';
import 'package:pdam_app/constants/app_theme.dart';
import 'package:pdam_app/constants/app_routes.dart';

class DashboardCustomerScreen extends StatelessWidget {
  const DashboardCustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardCustomerController controller =
        Get.put(DashboardCustomerController());
    final currency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset(
              'assets/logo_pdam.png',
              height: 32,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.water_drop, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 10),
            const Text(
              'PDAM App',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: controller.refreshData,
          ),
        ],
        elevation: 0,
      ),
      body: Obx(() {
        final isLoading = controller.isLoadingProfile.value ||
            controller.isLoadingTagihan.value;
        if (isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${controller.customerName.value}!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'No. Pelanggan: ${controller.customerNumber.value}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                      if (controller.serviceName.value.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Paket: ${controller.serviceName.value}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Stat cards
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Belum Bayar',
                        value: '${controller.totalBelumBayar}',
                        icon: Icons.receipt_long_outlined,
                        color: AppColors.warning,
                        suffix: 'tagihan',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Total Tagihan',
                        value: currency.format(controller.totalTagihan),
                        icon: Icons.account_balance_wallet_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Quick action
                if (controller.totalBelumBayar > 0) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color:
                              AppColors.warning.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: AppColors.warning),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Anda memiliki ${controller.totalBelumBayar} tagihan yang belum dibayar',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              Get.toNamed(AppRoutes.tagihanCustomer),
                          child: const Text('Lihat'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Riwayat terbaru
                const Text(
                  'Tagihan Terbaru',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                if (controller.riwayatTerbaru.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Belum ada riwayat tagihan',
                          style:
                              TextStyle(color: AppColors.textSecondary)),
                    ),
                  )
                else
                  ...controller.riwayatTerbaru
                      .map((t) => _TagihanTile(tagihan: t, currency: currency)),

                const SizedBox(height: 8),
                if (controller.tagihans.isNotEmpty)
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          Get.toNamed(AppRoutes.tagihanCustomer),
                      child: const Text('Lihat Semua Tagihan'),
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (i) {
          if (i == 0) return;
          if (i == 1) Get.toNamed(AppRoutes.tagihanCustomer);
          if (i == 2) Get.toNamed(AppRoutes.profilCustomer);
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

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? suffix;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (suffix != null)
            Text(suffix!,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _TagihanTile extends StatelessWidget {
  final TagihanModel tagihan;
  final NumberFormat currency;

  const _TagihanTile({required this.tagihan, required this.currency});

  @override
  Widget build(BuildContext context) {
    final bool isPaid = tagihan.paid;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (isPaid ? AppColors.success : AppColors.warning)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isPaid
                  ? Icons.check_circle_outline
                  : Icons.pending_outlined,
              color: isPaid ? AppColors.success : AppColors.warning,
              size: 20,
            ),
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
                    fontSize: 13,
                  ),
                ),
                Text(
                  currency.format(tagihan.price),
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: (isPaid ? AppColors.success : AppColors.warning)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              isPaid ? 'Lunas' : 'Belum',
              style: TextStyle(
                fontSize: 11,
                color: isPaid ? AppColors.success : AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}