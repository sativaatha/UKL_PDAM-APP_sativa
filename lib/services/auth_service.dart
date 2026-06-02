import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/services/api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await _api.post(
      AppConstants.authEndpoint,
      data: {
        'username': username,
        'password': password,
      },
    );
    return response;
  }

  Future<Map<String, dynamic>> registerAdmin({
    required String username,
    required String password,
    required String name,
    required String phone,
  }) async {
    final response = await _api.post(
      AppConstants.adminsEndpoint,
      data: {
        'username': username,
        'password': password,
        'name': name,
        'phone': phone,
      },
    );
    return response;
  }

  Future<Map<String, dynamic>> registerCustomer({
    required String username,
    required String password,
    required String name,
    required String phone,
    required String address,
    required String customerNumber,
    required int serviceId,
  }) async {
    final response = await _api.post(
      AppConstants.customersEndpoint,
      data: {
        'username': username,
        'password': password,
        'name': name,
        'phone': phone,
        'address': address,
        'customer_number': customerNumber,
        'service_id': serviceId,
      },
    );
    return response;
  }

  Future<Map<String, dynamic>> getAdminProfile() async {
    final response = await _api.get('${AppConstants.adminsEndpoint}/me');
    return response;
  }

  Future<Map<String, dynamic>> getCustomerProfile() async {
    final response = await _api.get('${AppConstants.customersEndpoint}/me');
    return response;
  }
}