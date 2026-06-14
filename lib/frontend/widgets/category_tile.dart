import 'package:flutter/material.dart';

class CategoryTile extends StatelessWidget {
  final String title;
  final double totalAmount;
  final VoidCallback onTap;

  const CategoryTile({
    super.key,
    required this.title,
    required this.totalAmount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: ListTile(
        title: Text(title),
        subtitle: Text('Total: ₹${totalAmount.toStringAsFixed(2)}'),
        trailing: const Icon(Icons.add),
        onTap: onTap,
      ),
    );
  }
}
