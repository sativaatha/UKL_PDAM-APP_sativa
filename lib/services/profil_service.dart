// lib/services/profil_service.dart
import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/services/api_service.dart';

class ProfilService {
  final ApiService _api = ApiService();

  // GET profil admin
  Future<Map<String, dynamic>> getProfilAdmin() async {
    final response = await _api.get(AppConstants.adminsEndpoint);
    if (response['success'] == true || response['data'] != null) {
      return response;
    }
    throw Exception(response['message'] ?? 'Gagal mengambil profil admin');
  }

  // GET profil customer
  Future<Map<String, dynamic>> getProfilCustomer() async {
    final response = await _api.get(AppConstants.customersEndpoint);
    if (response['success'] == true || response['data'] != null) {
      return response;
    }
    throw Exception(response['message'] ?? 'Gagal mengambil profil customer');
  }

  // PATCH update profil admin
  Future<Map<String, dynamic>> updateProfilAdmin({
    required int id,
    String? name,
    String? phone,
    String? username,
    String? password,
  }) async {
    final Map<String, dynamic> body = {};
    if (name != null) body['name'] = name;
    if (phone != null) body['phone'] = phone;
    if (username != null) body['username'] = username;
    if (password != null && password.isNotEmpty) body['password'] = password;

    final response = await _api.patch(
      '${AppConstants.adminsEndpoint}/$id',
      data: body,
    );
    return response;
  }

  // PATCH update profil customer
  Future<Map<String, dynamic>> updateProfilCustomer({
    required int id,
    String? name,
    String? phone,
    String? address,
    String? username,
    String? password,
  }) async {
    final Map<String, dynamic> body = {};
    if (name != null) body['name'] = name;
    if (phone != null) body['phone'] = phone;
    if (address != null) body['address'] = address;
    if (username != null) body['username'] = username;
    if (password != null && password.isNotEmpty) body['password'] = password;

    final response = await _api.patch(
      '${AppConstants.customersEndpoint}/$id',
      data: body,
    );
    return response;
  }
}