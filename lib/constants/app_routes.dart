// lib/constants/app_routes.dart
import 'package:get/get.dart';
import 'package:pdam_app/views/splash_screen.dart';
import 'package:pdam_app/views/login_screen.dart';
import 'package:pdam_app/views/register_admin_screen.dart';
import 'package:pdam_app/views/register_customer_screen.dart';
import 'package:pdam_app/views/dashboard_admin_screen.dart';
import 'package:pdam_app/views/kelola_layanan_screen.dart';
import 'package:pdam_app/views/kelola_customer_screen.dart';
import 'package:pdam_app/views/kelola_tagihan_screen.dart';
import 'package:pdam_app/views/profil_admin_screen.dart';
import 'package:pdam_app/views/dashboard_customer_screen.dart';
import 'package:pdam_app/views/tagihan_customer_screen.dart';
import 'package:pdam_app/views/pembayaran_customer_screen.dart';
import 'package:pdam_app/views/profil_customer_screen.dart';
import 'package:pdam_app/constants/app_constants.dart';

class AppRoutes {
  // ===== STATIC STRING CONSTANTS =====
  // (supaya bisa dipakai sebagai AppRoutes.login, AppRoutes.dashboardAdmin, dll)

  static const String splash = AppConstants.splashRoute;
  static const String login = AppConstants.loginRoute;
  static const String registerAdmin = AppConstants.registerAdminRoute;
  static const String registerCustomer = AppConstants.registerCustomerRoute;

  // Admin
  static const String dashboardAdmin = AppConstants.dashboardAdminRoute;
  static const String kelolaLayanan = AppConstants.kelolaLayananRoute;
  static const String kelolaCustomer = AppConstants.kelolaCustomerRoute;
  static const String kelolaTagihan = AppConstants.kelolaTagihanRoute;
  static const String profilAdmin = AppConstants.profilAdminRoute;

  // Customer
  static const String dashboardCustomer = AppConstants.dashboardCustomerRoute;
  static const String tagihanCustomer = AppConstants.tagihanCustomerRoute;
  static const String pembayaranCustomer = AppConstants.pembayaranCustomerRoute;
  static const String profilCustomer = AppConstants.profilCustomerRoute;

  // ===== GET PAGES =====
  static final routes = [
    GetPage(
      name: AppConstants.splashRoute,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppConstants.loginRoute,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppConstants.registerAdminRoute,
      page: () => const RegisterAdminScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppConstants.registerCustomerRoute,
      page: () => const RegisterCustomerScreen(),
      transition: Transition.rightToLeft,
    ),
    // Admin
    GetPage(
      name: AppConstants.dashboardAdminRoute,
      page: () => const DashboardAdminScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppConstants.kelolaLayananRoute,
      page: () => const KelolaLayananScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppConstants.kelolaCustomerRoute,
      page: () => const KelolaCustomerScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppConstants.kelolaTagihanRoute,
      page: () => const KelolaTagihanScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppConstants.profilAdminRoute,
      page: () => const ProfilAdminScreen(),
      transition: Transition.rightToLeft,
    ),
    // Customer
    GetPage(
      name: AppConstants.dashboardCustomerRoute,
      page: () => const DashboardCustomerScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppConstants.tagihanCustomerRoute,
      page: () => const TagihanCustomerScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppConstants.pembayaranCustomerRoute,
      page: () => const PembayaranCustomerScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppConstants.profilCustomerRoute,
      page: () => const ProfilCustomerScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}