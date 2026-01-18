import 'package:flutter/material.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final Map<String, dynamic> booking;

  const BookingConfirmationScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final tests = (booking['tests'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
    final appointment = booking['appointmentDate'];

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Confirmation')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booking ID: ${booking['_id'] ?? booking['id'] ?? ''}'),
            const SizedBox(height: 6),
            Text('Name: ${booking['name'] ?? ''}'),
            Text('Center: ${booking['centerName'] ?? ''}'),
            Text('Total: ₹${booking['total'] ?? ''}'),
            Text('Appointment: ${appointment ?? 'Not set'}'),
            const SizedBox(height: 12),
            const Text('Tests:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...tests.map((t) => ListTile(title: Text(t['name'] ?? ''), trailing: Text('₹${t['price'] ?? ''}'))),
          ],
        ),
      ),
    );
  }
}
