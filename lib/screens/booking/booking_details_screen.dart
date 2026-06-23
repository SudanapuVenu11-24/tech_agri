import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/equipment_model.dart';
import '../../models/booking_model.dart';
import '../../services/payment_service.dart';
import '../../services/firebase_service.dart';
import '../../providers/auth_provider.dart';
import 'package:intl/intl.dart';

class BookingDetailsScreen extends StatefulWidget {
  final EquipmentModel equipment;

  const BookingDetailsScreen({super.key, required this.equipment});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  final PaymentService _paymentService = PaymentService();
  final FirebaseService _firebaseService = FirebaseService();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _paymentService.onSuccess = (response) => _completeBooking();
  }

  void _completeBooking() async {
    setState(() => _isProcessing = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    int days = _endDate!.difference(_startDate!).inDays + 1;
    double totalAmount = days * widget.equipment.price;

    final booking = BookingModel(
      bookingId: 'BK${DateTime.now().millisecondsSinceEpoch}',
      userId: authProvider.userModel?.userId ?? 'guest',
      equipmentId: widget.equipment.equipmentId,
      startDate: _startDate!,
      endDate: _endDate!,
      status: 'Pending',
      amount: totalAmount,
    );

    try {
      await _firebaseService.createBooking(booking);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking Successful!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Scaffold(
      appBar: AppBar(title: Text(widget.equipment.name)),
      body: _isProcessing 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              widget.equipment.image,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.image, size: 200),
            ),
            const SizedBox(height: 16),
            Text(
              widget.equipment.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              'Category: ${widget.equipment.category}',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(widget.equipment.description.isEmpty
                ? 'No description available.'
                : widget.equipment.description),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: const Text('Start Date'),
                    subtitle: Text(_startDate == null
                        ? 'Select Date'
                        : DateFormat('dd MMM yyyy').format(_startDate!)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (picked != null) setState(() => _startDate = picked);
                    },
                  ),
                ),
                Expanded(
                  child: ListTile(
                    title: const Text('End Date'),
                    subtitle: Text(_endDate == null
                        ? 'Select Date'
                        : DateFormat('dd MMM yyyy').format(_endDate!)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _startDate ?? DateTime.now(),
                        firstDate: _startDate ?? DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 60)),
                      );
                      if (picked != null) setState(() => _endDate = picked);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  if (_startDate == null || _endDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select dates')),
                    );
                    return;
                  }
                  
                  int days = _endDate!.difference(_startDate!).inDays + 1;
                  double totalAmount = days * widget.equipment.price;

                  if (!_firebaseService.isInitialized) {
                    // MOCK PAYMENT IN TEST MODE
                    _completeBooking();
                    return;
                  }

                  _paymentService.openCheckout(
                    amount: totalAmount,
                    name: widget.equipment.name,
                    description: 'Rental for $days days',
                    email: authProvider.userModel?.email ?? 'farmer@example.com',
                    contact: authProvider.userModel?.phone ?? '9876543210',
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Proceed to Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
