import 'package:flutter/material.dart';
import '../../models/blood_bank.dart';
import '../../api/api_service.dart';

class BloodInventorySheet extends StatelessWidget {
  final BloodBank bloodBank;

  const BloodInventorySheet({
    super.key,
    required this.bloodBank,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Blood Bank Name
          Text(
            bloodBank.name,
            style: Theme.of(context).textTheme.headlineSmall,
          ),

          const SizedBox(height: 12),

          // Blood Inventory
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: bloodBank.bloodInventory.entries.map((entry) {
              return Chip(
                label: Text('${entry.key} : ${entry.value} units'),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Request Blood Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                final bloodType = bloodBank.bloodInventory.keys.isNotEmpty
                    ? bloodBank.bloodInventory.keys.first
                    : 'O+';

                final success = await ApiService.sendBloodRequest(
                  name: 'User',
                  bloodType: bloodType,
                  units: 1,
                  contact: '9999999999',
                  purpose: 'Emergency',
                );

                // ✅ FIX: Check if widget is still mounted
                if (!context.mounted) return;

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Blood request sent successfully!'
                          : 'Failed to send blood request',
                    ),
                    backgroundColor:
                        success ? Colors.green : Colors.red,
                  ),
                );
              },
              child: const Text(
                'Request Blood',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
