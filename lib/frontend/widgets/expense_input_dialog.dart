import 'package:flutter/material.dart';

class ExpenseInputDialog extends StatefulWidget {
  final String category;
  final void Function(double) onSubmit;

  const ExpenseInputDialog({
    super.key,
    required this.category,
    required this.onSubmit,
  });

  @override
  State<ExpenseInputDialog> createState() => _ExpenseInputDialogState();
}

class _ExpenseInputDialogState extends State<ExpenseInputDialog> {
  final _controller = TextEditingController();

  void _submit() {
    final value = double.tryParse(_controller.text);
    if (value != null && value > 0) {
      widget.onSubmit(value);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add ${widget.category} Expense'),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'Enter amount (₹)'),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
