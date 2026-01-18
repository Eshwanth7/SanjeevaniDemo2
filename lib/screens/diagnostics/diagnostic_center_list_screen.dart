// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import '../../models/cart_item.dart';
import '../../models/diagnostic_center.dart';
import '../../models/diagnostic_test.dart';
import 'test_list_sheet.dart';
import 'cart_sheet.dart';
import '../../api/api_service.dart';
import '../booking_confirmation.dart';

class DiagnosticCenterListScreen extends StatefulWidget {
  const DiagnosticCenterListScreen({super.key});

  @override
  State<DiagnosticCenterListScreen> createState() =>
      _DiagnosticCenterListScreenState();
}

class _DiagnosticCenterListScreenState
    extends State<DiagnosticCenterListScreen> {
  final List<CartItem> cart = [];

  final centers = [
    DiagnosticCenter(
      name: 'City Diagnostics',
      address: 'Health Street',
      distance: 1.5,
      tests: [
        DiagnosticTest(
          name: 'CBC',
          description: 'Blood analysis',
          price: 500,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostic Centers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: cart.isEmpty
                ? null
                : () => showModalBottomSheet(
                      context: context,
                      builder: (_) => CartSheet(
                        cartItems: cart,
                        onBookAppointment: () async {
                          // Ask for user details + appointment date/time
                          final result = await showDialog<Map<String, dynamic>>(
                            context: context,
                            builder: (ctx) {
                              final nameCtrl = TextEditingController();
                              final contactCtrl = TextEditingController();
                              DateTime? appointmentDate;
                              String? error;

                              return StatefulBuilder(builder: (ctx2, setState2) {
                                String formattedDate() {
                                  if (appointmentDate == null) return 'Pick appointment date/time';
                                  return '${appointmentDate!.toLocal()}'.split('.').first;
                                }

                                return AlertDialog(
                                  title: const Text('Enter details'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                                      TextField(controller: contactCtrl, decoration: const InputDecoration(labelText: 'Contact')),
                                      const SizedBox(height: 8),
                                      OutlinedButton(
                                        onPressed: () async {
                                          final d = await showDatePicker(
                                            context: ctx2,
                                            initialDate: DateTime.now(),
                                            firstDate: DateTime.now(),
                                            lastDate: DateTime.now().add(const Duration(days: 365)),
                                          );
                                          if (d == null) return;
                                          final t = await showTimePicker(context: ctx2, initialTime: TimeOfDay.now());
                                          if (t == null) return;
                                          setState2(() {
                                            appointmentDate = DateTime(d.year, d.month, d.day, t.hour, t.minute);
                                            error = null;
                                          });
                                        },
                                        child: Text(formattedDate()),
                                      ),
                                      if (error != null) Padding(padding: const EdgeInsets.only(top:8.0), child: Text(error!, style: const TextStyle(color: Colors.red))),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.of(ctx2).pop(), child: const Text('Cancel')),
                                    ElevatedButton(
                                      onPressed: () {
                                        final name = nameCtrl.text.trim();
                                        final contact = contactCtrl.text.trim();
                                        if (name.isEmpty || contact.isEmpty) {
                                          setState2(() => error = 'Name and contact are required');
                                          return;
                                        }
                                        if (appointmentDate == null) {
                                          setState2(() => error = 'Please pick appointment date/time');
                                          return;
                                        }
                                        Navigator.of(ctx2).pop({'name': name, 'contact': contact, 'appointmentDate': appointmentDate!.toIso8601String()});
                                      },
                                      child: const Text('Book'),
                                    ),
                                  ],
                                );
                              });
                            },
                          );

                          if (result == null) return;
                          if (!mounted) return;

                          final name = result['name'] ?? '';
                          final contact = result['contact'] ?? '';
                          final appointmentDate = DateTime.parse(result['appointmentDate']);

                          // Prepare tests list
                          final tests = cart.map((c) => {'name': c.test.name, 'price': c.test.price}).toList();
                          final total = cart.fold(0.0, (s, i) => s + i.test.price);
                          final centerName = cart.first.center.name;

                          final saved = await ApiService.sendBooking(
                            name: name,
                            contact: contact,
                            centerName: centerName,
                            tests: tests,
                            total: total,
                            appointmentDate: appointmentDate,
                          );

                          if (saved != null) {
                            if (!mounted) return;
                            Navigator.of(context).pop(); // close bottom sheet
                            setState(() => cart.clear());
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookingConfirmationScreen(booking: saved)));
                          } else {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking failed')));
                          }
                        },
                        onRemove: (index) {
                          setState(() {
                            cart.removeAt(index);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed from cart')));
                        },
                      ),
                    ),
          )
        ],
      ),
      body: ListView.builder(
        itemCount: centers.length,
        itemBuilder: (_, i) {
          return ListTile(
            title: Text(centers[i].name),
            onTap: () => showModalBottomSheet(
              context: context,
              builder: (_) => TestListSheet(
                center: centers[i],
                onAddToCart: (test) {
                  setState(() {
                    cart.add(CartItem(test: test, center: centers[i]));
                  });
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
