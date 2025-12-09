import 'package:flutter/material.dart';
import 'user.dart';
import 'dining_table.dart';

class Booking {
  final int id;
  final int tableId;
  final int tableNumber;
  final String customerName;
  final String customerPhone;
  final int numberOfPeople;
  final DateTime bookingDate;
  final String bookingTime;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
   final User? user;
  final DiningTable? table;

  Booking({
    required this.id,
    required this.tableId,
    required this.tableNumber,
    required this.customerName,
    required this.customerPhone,
    required this.numberOfPeople,
    required this.bookingDate,
    required this.bookingTime,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.user,
    this.table,
  });

  Booking copyWith({
    int? id,
    int? tableId,
    int? tableNumber,
    String? customerName,
    String? customerPhone,
    int? numberOfPeople,
    DateTime? bookingDate,
    String? bookingTime,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    User? user,
    DiningTable? table,
  }) {
    return Booking(
      id: id ?? this.id,
      tableId: tableId ?? this.tableId,
      tableNumber: tableNumber ?? this.tableNumber,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      numberOfPeople: numberOfPeople ?? this.numberOfPeople,
      bookingDate: bookingDate ?? this.bookingDate,
      bookingTime: bookingTime ?? this.bookingTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
      table: table ?? this.table,
    );
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as int,
      tableId: json['table_id'] as int? ?? json['table']?['id'] as int? ?? 0,
      tableNumber: json['table']?['number'] as int? ?? json['table_number'] as int? ?? 0,
      customerName: json['customer_name'] as String,
      customerPhone: json['customer_phone'] as String,
      numberOfPeople: json['number_of_people'] as int,
      bookingDate: DateTime.parse(json['booking_date'] as String),
      bookingTime: json['booking_time'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      user: json['user'] != null ? User.fromJson(json['user'] as Map<String, dynamic>) : null,
      table: json['table'] != null ? DiningTable.fromJson(json['table'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'table_id': tableId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'number_of_people': numberOfPeople,
      'booking_date': bookingDate.toIso8601String().split('T')[0],
      'booking_time': bookingTime,
      'status': status,
    };
  }

  Map<String, dynamic> toJsonForCreate() {
    return {
      'table_id': tableId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'number_of_people': numberOfPeople,
      'booking_date': bookingDate.toIso8601String().split('T')[0],
      'booking_time': bookingTime,
      'status': status,
    };
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Pendiente';
      case 'confirmed':
        return 'Confirmada';
      case 'cancelled':
        return 'Cancelada';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

