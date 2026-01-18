import 'package:flutter/material.dart';
import '../../models/cart_item.dart';

class CartSheet extends StatelessWidget {
  final List<CartItem> cartItems;
  final VoidCallback onBookAppointment;
  final ValueChanged<int>? onRemove;

  const CartSheet({
    super.key,
    required this.cartItems,
    required this.onBookAppointment,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final total = cartItems.fold(0.0, (s, i) => s + i.test.price);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Your Cart', style: TextStyle(fontSize: 18)),
          ...cartItems.asMap().entries.map((entry) {
            final index = entry.key;
            final e = entry.value;
            return ListTile(
              title: Text(e.test.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('₹${e.test.price}'),
                  const SizedBox(width: 8),
                  IconButton(
                    key: Key('cart-remove-$index'),
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      if (onRemove != null) onRemove!(index);
                      // close sheet after removal
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            );
          }),
          Text('Total: ₹$total'),
          ElevatedButton(
            onPressed: onBookAppointment,
            child: const Text('Book Appointment'),
          ),
        ],
      ),
    );
  }
}
