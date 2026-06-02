// lib/services/customer_service.dart
import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/models/customer_model.dart';
import 'package:pdam_app/services/api_service.dart';

class CustomerService {
  final ApiService _api = ApiService();

  // GET all customers
  Future<List<CustomerModel>> getCustomers() async {
    final response = await _api.get(AppConstants.customersEndpoint);
    if (response['success'] == true || response['data'] != null) {
      final List data = response['data'] ?? [];
      return data.map((e) => CustomerModel.fromJson(e)).toList();
    }
    throw Exception(response['message'] ?? 'Gagal mengambil data customer');
  }

  // GET customer by id
  Future<CustomerModel> getCustomerById(int id) async {
    final response =
        await _api.get('${AppConstants.customersEndpoint}/$id');
    if (response['success'] == true || response['data'] != null) {
      return CustomerModel.fromJson(response['data']);
    }
    throw Exception(response['message'] ?? 'Gagal mengambil data customer');
  }

  // GET customer by token (untuk customer login)
  Future<CustomerModel> getMyProfile() async {
    final response =
        await _api.get('${AppConstants.customersEndpoint}/me');
    if (response['success'] == true || response['data'] != null) {
      return CustomerModel.fromJson(response['data']);
    }
    throw Exception(response['message'] ?? 'Gagal mengambil profil');
  }

  // POST create customer (admin)
  Future<Map<String, dynamic>> createCustomer({
    required String name,
    required String phone,
    required String address,
    required int serviceId,
    required String username,
    required String password,
  }) async {
    final response = await _api.post(
      AppConstants.customersEndpoint,
      data: {
        'name': name,
        'phone': phone,
        'address': address,
        'service_id': serviceId,
        'username': username,
        'password': password,
      },
    );
    return response;
  }

  // PATCH update customer
  Future<Map<String, dynamic>> updateCustomer({
    required int id,
    String? name,
    String? phone,
    String? address,
    int? serviceId,
  }) async {
    final Map<String, dynamic> body = {};
    if (name != null) body['name'] = name;
    if (phone != null) body['phone'] = phone;
    if (address != null) body['address'] = address;
    if (serviceId != null) body['service_id'] = serviceId;

    final response = await _api.patch(
      '${AppConstants.customersEndpoint}/$id',
      data: body,
    );
    return response;
  }

  // DELETE customer
  Future<Map<String, dynamic>> deleteCustomer(int id) async {
    final response =
        await _api.delete('${AppConstants.customersEndpoint}/$id');
    return response;
  }
}