import 'package:dio/dio.dart';
import '../models/booking.dart';
import 'api_service.dart';

class BookingService {
  final ApiService _apiService = ApiService();

  Future<List<Booking>> getBookings() async {
    try {
      final response = await _apiService.dio.get('/bookings');
      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => Booking.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error al obtener reservas: ${e.toString()}');
    }
  }

  Future<Booking?> getBooking(int id) async {
    try {
      final response = await _apiService.dio.get('/bookings/$id');
      if (response.data['success'] == true) {
        return Booking.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener la reserva: ${e.toString()}');
    }
  }

  Future<Booking> createBooking(Booking booking) async {
    try {
      final response = await _apiService.dio.post(
        '/bookings',
        data: booking.toJsonForCreate(),
      );
      if (response.data['success'] == true) {
        return Booking.fromJson(response.data['data']);
      }
      throw Exception('Error al crear la reserva');
    } on DioException catch (e) {
      if (e.response?.data is Map) {
        final data = e.response?.data as Map;
        throw Exception(data['message'] ?? 'Error al crear la reserva');
      }
      throw Exception('Error al crear la reserva: ${e.message}');
    }
  }

  Future<Booking> updateBooking(int id, Booking booking) async {
    try {
      final response = await _apiService.dio.put(
        '/bookings/$id',
        data: booking.toJson(),
      );
      if (response.data['success'] == true) {
        return Booking.fromJson(response.data['data']);
      }
      throw Exception('Error al actualizar la reserva');
    } on DioException catch (e) {
      if (e.response?.data is Map) {
        final data = e.response?.data as Map;
        throw Exception(data['message'] ?? 'Error al actualizar la reserva');
      }
      throw Exception('Error al actualizar la reserva: ${e.message}');
    }
  }

  Future<bool> deleteBooking(int id) async {
    try {
      final response = await _apiService.dio.delete('/bookings/$id');
      return response.data['success'] == true;
    } catch (e) {
      throw Exception('Error al eliminar la reserva: ${e.toString()}');
    }
  }
}

