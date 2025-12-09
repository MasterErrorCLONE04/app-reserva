import 'package:dio/dio.dart';
import '../models/dining_table.dart';
import 'api_service.dart';

class TableService {
  final ApiService _apiService = ApiService();

  Future<List<DiningTable>> getTables() async {
    try {
      final response = await _apiService.dio.get('/tables');
      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        return data.map((e) => DiningTable.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}

