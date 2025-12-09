import 'package:flutter/foundation.dart';
import '../models/booking.dart';
import '../services/booking_service.dart';

class BookingProvider with ChangeNotifier {
  final BookingService _bookingService = BookingService();
  
  List<Booking> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Booking> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadBookings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookings = await _bookingService.getBookings();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createBooking(Booking booking) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newBooking = await _bookingService.createBooking(booking);
      _bookings.add(newBooking);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateBooking(int id, Booking booking) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedBooking = await _bookingService.updateBooking(id, booking);
      final index = _bookings.indexWhere((b) => b.id == id);
      if (index != -1) {
        _bookings[index] = updatedBooking;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> setStatus(int id, String status) async {
    final booking = _bookings.firstWhere(
      (b) => b.id == id,
      orElse: () => Booking(
        id: id,
        tableId: 0,
        tableNumber: 0,
        customerName: '',
        customerPhone: '',
        numberOfPeople: 1,
        bookingDate: DateTime.now(),
        bookingTime: '00:00:00',
        status: status,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    final updated = booking.copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );

    return updateBooking(id, updated);
  }

  Future<bool> deleteBooking(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _bookingService.deleteBooking(id);
      if (success) {
        _bookings.removeWhere((b) => b.id == id);
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

