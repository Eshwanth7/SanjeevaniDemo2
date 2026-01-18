import 'package:flutter/material.dart';
import '../../models/diagnostic_center.dart';
import '../../models/diagnostic_test.dart';

class TestListSheet extends StatelessWidget {
  final DiagnosticCenter center;
  final Function(DiagnosticTest) onAddToCart;

  const TestListSheet({
    super.key,
    required this.center,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: center.tests.map((test) {
        return Card(
          child: ListTile(
            title: Text(test.name),
            subtitle: Text(test.description),
            trailing: ElevatedButton(
              onPressed: () {
                onAddToCart(test);
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ),
        );
      }).toList(),
    );
  }
}
