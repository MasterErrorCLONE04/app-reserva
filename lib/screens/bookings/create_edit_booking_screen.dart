import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/booking_provider.dart';
import '../../models/booking.dart';
import '../../models/dining_table.dart';
import '../../services/table_service.dart';

class CreateEditBookingScreen extends StatefulWidget {
  final Booking? booking;
  final bool isAdmin;

  const CreateEditBookingScreen({
    super.key,
    this.booking,
    this.isAdmin = false,
  });

  @override
  State<CreateEditBookingScreen> createState() =>
      _CreateEditBookingScreenState();
}

class _CreateEditBookingScreenState extends State<CreateEditBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _peopleController = TextEditingController();
  final _timeController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedStatus = 'pending';
  int _selectedTable = 1;
  List<DiningTable> _tables = [];
  bool _tablesLoading = true;
  String? _tablesError;
  final TableService _tableService = TableService();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadTables();
    if (widget.booking != null) {
      _nameController.text = widget.booking!.customerName;
      _phoneController.text = widget.booking!.customerPhone;
      _peopleController.text = widget.booking!.numberOfPeople.toString();
      _timeController.text = widget.booking!.bookingTime.substring(0, 5);
      _selectedDate = widget.booking!.bookingDate;
      _selectedStatus = widget.booking!.status;
      _selectedTable = widget.booking!.tableNumber;
    } else {
      // hora inicial por defecto
      _timeController.text = '12:00';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _peopleController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _loadTables() async {
    setState(() {
      _tablesLoading = true;
      _tablesError = null;
    });
    try {
      final tables = await _tableService.getTables();
      setState(() {
        _tables = tables;
        if (_tables.isNotEmpty) {
          // Si no hay selección previa o no coincide, tomar la primera mesa disponible
          if (!_tables.any((t) => t.id == _selectedTable)) {
            _selectedTable = _tables.first.id;
          }
        } else {
          _tablesError = 'No hay mesas disponibles';
        }
        _tablesLoading = false;
      });
    } catch (e) {
      setState(() {
        _tablesError = 'No se pudieron cargar las mesas';
        _tablesLoading = false;
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final parts = _timeController.text.split(':');
    final initHour = int.tryParse(parts.firstOrNull ?? '') ?? 12;
    final initMinute = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0;

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: initHour,
        minute: initMinute,
      ),
    );
    if (picked != null) {
      setState(() {
        _timeController.text =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (_tablesLoading || _tablesError != null || _tables.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay mesas disponibles')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final bookingProvider =
        Provider.of<BookingProvider>(context, listen: false);

    final booking = Booking(
      id: widget.booking?.id ?? 0,
      tableId: _selectedTable,
      tableNumber: _tables.firstWhere((t) => t.id == _selectedTable, orElse: () => DiningTable(id: _selectedTable, number: _selectedTable)).number,
      customerName: _nameController.text.trim(),
      customerPhone: _phoneController.text.trim(),
      numberOfPeople: int.parse(_peopleController.text),
      bookingDate: _selectedDate,
      bookingTime: '${_timeController.text}:00',
      status: widget.isAdmin ? _selectedStatus : 'pending',
      createdAt: widget.booking?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    setState(() {
      _submitting = true;
    });

    bool success;
    if (widget.booking == null) {
      success = await bookingProvider.createBooking(booking);
    } else {
      success = await bookingProvider.updateBooking(booking.id, booking);
    }

    setState(() {
      _submitting = false;
    });

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.booking == null
              ? 'Reserva creada exitosamente'
              : 'Reserva actualizada exitosamente'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              bookingProvider.errorMessage ?? 'Error al guardar la reserva'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.booking != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Reserva' : 'Nueva Reserva'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del Cliente',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa el nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (_tablesLoading)
                const Center(child: CircularProgressIndicator())
              else if (_tablesError != null)
                Column(
                  children: [
                    Text(
                      _tablesError!,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _loadTables,
                      child: const Text('Reintentar'),
                    )
                  ],
                )
              else
                DropdownButtonFormField<int>(
                  initialValue: _selectedTable,
                  decoration: const InputDecoration(
                    labelText: 'Mesa',
                    prefixIcon: Icon(Icons.event_seat),
                    border: OutlineInputBorder(),
                  ),
                  items: _tables
                      .map((t) => DropdownMenuItem(
                            value: t.id,
                            child: Text('Mesa ${t.number}'),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedTable = value;
                      });
                    }
                  },
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa el teléfono';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _peopleController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Número de Personas',
                  prefixIcon: Icon(Icons.people),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa el número de personas';
                  }
                  final num = int.tryParse(value);
                  if (num == null || num < 1) {
                    return 'Debe ser un número mayor a 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    DateFormat('dd/MM/yyyy').format(_selectedDate),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _selectTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Hora',
                    prefixIcon: Icon(Icons.access_time),
                    border: OutlineInputBorder(),
                  ),
                  child: TextFormField(
                    controller: _timeController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor selecciona la hora';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (widget.isAdmin)
                DropdownButtonFormField<String>(
                  initialValue: _selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Estado',
                    prefixIcon: Icon(Icons.info),
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'pending',
                      child: Text('Pendiente'),
                    ),
                    DropdownMenuItem(
                      value: 'confirmed',
                      child: Text('Confirmada'),
                    ),
                    DropdownMenuItem(
                      value: 'cancelled',
                      child: Text('Cancelada'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedStatus = value;
                      });
                    }
                  },
                )
              else
                const SizedBox.shrink(),
              const SizedBox(height: 32),
              Consumer<BookingProvider>(
                builder: (context, bookingProvider, _) {
                  return ElevatedButton(
                    onPressed: (bookingProvider.isLoading || _submitting)
                        ? null
                        : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: bookingProvider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isEdit ? 'Actualizar Reserva' : 'Crear Reserva'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

