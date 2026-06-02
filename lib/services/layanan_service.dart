// lib/services/layanan_service.dart
import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/models/layanan_model.dart';
import 'package:pdam_app/services/api_service.dart';

class LayananService {
  final ApiService _api = ApiService();

  // GET all layanan
  Future<List<LayananModel>> getLayanan() async {
    try {
      final response = await _api.get(AppConstants.servicesEndpoint);
      print('LAYANAN RESPONSE: $response');
      List? data;
      if (response['data'] != null) {
        data = response['data'] as List?;
      } else if (response['services'] != null) {
        data = response['services'] as List?;
      }
      if (data != null) {
        return data.map((e) => LayananModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil data layanan: $e');
    }
  }

  // GET layanan by id
  Future<LayananModel> getLayananById(int id) async {
    final response = await _api.get('${AppConstants.servicesEndpoint}/$id');
    if (response['data'] != null) {
      return LayananModel.fromJson(response['data']);
    }
    throw Exception(response['message'] ?? 'Gagal mengambil data layanan');
  }

  // POST create layanan
  Future<Map<String, dynamic>> createLayanan({
    required String name,
    required int minUsage,
    required int maxUsage,
    required int price,
  }) async {
    final response = await _api.post(
      AppConstants.servicesEndpoint,
      data: {
        'name': name,
        'min_usage': minUsage,
        'max_usage': maxUsage,
        'price': price,
      },
    );
    return response;
  }

  // PATCH update layanan
  Future<Map<String, dynamic>> updateLayanan({
    required int id,
    String? name,
    int? minUsage,
    int? maxUsage,
    int? price,
  }) async {
    final Map<String, dynamic> body = {};
    if (name != null) body['name'] = name;
    if (minUsage != null) body['min_usage'] = minUsage;
    if (maxUsage != null) body['max_usage'] = maxUsage;
    if (price != null) body['price'] = price;

    final response = await _api.patch(
      '${AppConstants.servicesEndpoint}/$id',
      data: body,
    );
    return response;
  }

  // DELETE layanan
  Future<Map<String, dynamic>> deleteLayanan(int id) async {
    final response = await _api.delete('${AppConstants.servicesEndpoint}/$id');
    return response;
  }
}