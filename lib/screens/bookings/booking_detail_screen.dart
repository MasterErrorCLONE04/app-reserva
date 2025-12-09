import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/booking.dart';
import 'create_edit_booking_screen.dart';

class BookingDetailScreen extends StatefulWidget {
  final int bookingId;

  const BookingDetailScreen({
    super.key,
    required this.bookingId,
  });

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  Booking? _booking;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooking();
  }

  Future<void> _loadBooking() async {
    final bookingProvider =
        Provider.of<BookingProvider>(context, listen: false);
    final booking = bookingProvider.bookings
        .firstWhere((b) => b.id == widget.bookingId, orElse: () {
      return bookingProvider.bookings.first;
    });

    setState(() {
      _booking = booking;
      _isLoading = false;
    });
  }

  Future<void> _deleteBooking() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar esta reserva?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final bookingProvider =
        Provider.of<BookingProvider>(context, listen: false);
    final success = await bookingProvider.deleteBooking(widget.bookingId);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reserva eliminada exitosamente')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              bookingProvider.errorMessage ?? 'Error al eliminar la reserva'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.user?.isAdmin ?? false;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de Reserva')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de Reserva')),
        body: const Center(child: Text('Reserva no encontrada')),
      );
    }

    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Reserva'),
        actions: isAdmin
            ? [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreateEditBookingScreen(
                          booking: _booking,
                          isAdmin: isAdmin,
                        ),
                      ),
                    ).then((_) => _loadBooking());
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: _deleteBooking,
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _booking!.customerName,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _booking!.statusColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _booking!.statusColor,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            _booking!.statusLabel,
                            style: TextStyle(
                              color: _booking!.statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    _DetailRow(
                      icon: Icons.people,
                      label: 'Número de personas',
                      value: '${_booking!.numberOfPeople}',
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      icon: Icons.calendar_today,
                      label: 'Fecha',
                      value: dateFormat.format(_booking!.bookingDate),
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      icon: Icons.access_time,
                      label: 'Hora',
                      value: _booking!.bookingTime.substring(0, 5),
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      icon: Icons.phone,
                      label: 'Teléfono',
                      value: _booking!.customerPhone,
                    ),
                    _DetailRow(
                      icon: Icons.event_seat,
                      label: 'Mesa',
                      value: 'Mesa ${_booking!.tableNumber}',
                    ),
                    if (isAdmin && _booking!.user != null) ...[
                      const SizedBox(height: 16),
                      _DetailRow(
                        icon: Icons.account_circle,
                        label: 'Creado por',
                        value: _booking!.user!.name,
                      ),
                    ],
                    const Divider(height: 32),
                    _DetailRow(
                      icon: Icons.calendar_view_day,
                      label: 'Creada',
                      value: DateFormat('dd/MM/yyyy HH:mm')
                          .format(_booking!.createdAt),
                    ),
                    const SizedBox(height: 8),
                    _DetailRow(
                      icon: Icons.update,
                      label: 'Actualizada',
                      value: DateFormat('dd/MM/yyyy HH:mm')
                          .format(_booking!.updatedAt),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _ActionButtons(
              booking: _booking!,
              isAdmin: isAdmin,
              onStatusChanged: _loadBooking,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final Booking booking;
  final bool isAdmin;
  final VoidCallback onStatusChanged;

  const _ActionButtons({
    required this.booking,
    required this.isAdmin,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isOwner = authProvider.user?.id == booking.user?.id;
    final isPending = booking.status == 'pending';
    final isCancelled = booking.status == 'cancelled';

    final buttons = <Widget>[];

    if (isAdmin && isPending) {
      buttons.add(
        ElevatedButton.icon(
          icon: const Icon(Icons.check),
          label: const Text('Confirmar'),
          onPressed: () async {
            await bookingProvider.setStatus(booking.id, 'confirmed');
            onStatusChanged();
          },
        ),
      );
    }

    if ((isOwner || isAdmin) && !isCancelled) {
      buttons.add(
        OutlinedButton.icon(
          icon: const Icon(Icons.cancel),
          label: const Text('Cancelar'),
          onPressed: () async {
            await bookingProvider.setStatus(booking.id, 'cancelled');
            onStatusChanged();
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
          ),
        ),
      );
    }

    if (buttons.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...buttons.map((b) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: b,
            )),
      ],
    );
  }
}

