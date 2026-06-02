// lib/constants/app_constants.dart
class AppConstants {
  // ===== API =====
  static const String baseUrl = 'https://learn.smktelkom-mlg.sch.id/pdam';
  static const String appKey = '586cdbeb988877ba106bed2b04b9bfb3042d3678';

  // ===== ENDPOINTS =====
  static const String authEndpoint = '/auth';
  static const String adminsEndpoint = '/admins';
  static const String customersEndpoint = '/customers';
  static const String servicesEndpoint = '/services';
  static const String billsEndpoint = '/bills';
  static const String paymentsEndpoint = '/payments';

  // ===== STORAGE KEYS =====
  static const String keyToken = 'token';
  static const String keyRole = 'role';
  static const String keyRememberMe = 'remember_me';
  static const String keyUsername = 'saved_username';
  static const String keyPassword = 'saved_password';

  // ===== ROUTES =====
  static const String splashRoute = '/';
  static const String loginRoute = '/login';
  static const String registerAdminRoute = '/register-admin';
  static const String registerCustomerRoute = '/register-customer';

  // Admin
  static const String dashboardAdminRoute = '/dashboard-admin';
  static const String kelolaLayananRoute = '/kelola-layanan';
  static const String kelolaCustomerRoute = '/kelola-customer';
  static const String kelolaTagihanRoute = '/kelola-tagihan';
  static const String profilAdminRoute = '/profil-admin';

  // Customer
  static const String dashboardCustomerRoute = '/dashboard-customer';
  static const String tagihanCustomerRoute = '/tagihan-customer';
  static const String pembayaranCustomerRoute = '/pembayaran-customer';
  static const String profilCustomerRoute = '/profil-customer';
}