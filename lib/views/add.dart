import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:acs314_project/configs/api.dart';
import 'package:acs314_project/controllers/usercontroller.dart';

class AddExpenseScreen extends StatefulWidget {
  final VoidCallback? onSaved;
  const AddExpenseScreen({super.key, this.onSaved});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  String title = '';
  double amount = 0;
  String category = 'Food';
  DateTime selectedDate = DateTime.now();
  bool _isSaving = false;

  final List<String> categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Other',
  ];

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> saveExpense() async {
    final user = Get.isRegistered<UserController>()
        ? Get.find<UserController>()
        : Get.put(UserController(), permanent: true);
    final userId = user.id.value;

    if (userId == 0) {
      _message("Please log in first");
      return;
    }

    setState(() => _isSaving = true);
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/save_expenses.php"),
            body: {
              'user_id': userId.toString(),
              'title': title,
              'amount': amount.toString(),
              'category': category,
              'expense_date': selectedDate.toIso8601String().split('T')[0],
            },
          )
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == 1) {
        _message("Expense Saved");
        _formKey.currentState!.reset();
        setState(() {
          category = 'Food';
          selectedDate = DateTime.now();
        });

        if (widget.onSaved != null) {
          widget.onSaved!(); // used when this screen is a tab
        } else {
          Navigator.pop(context, true); // used when pushed as its own page
        }
      } else {
        _message(data["message"] ?? "Failed to save");
      }
    } catch (e) {
      if (!mounted) return;
      _message("Error: $e");
    }
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: "Title"),
                onSaved: (value) => title = value ?? '',
                validator: (value) =>
                    value == null || value.isEmpty ? "Enter title" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Amount"),
                keyboardType: TextInputType.number,
                onSaved: (value) => amount = double.tryParse(value ?? '') ?? 0,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter an amount';
                  }
                  final parsed = double.tryParse(value);
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                value: category,
                items: categories
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) => setState(() => category = value!),
                decoration: const InputDecoration(labelText: "Category"),
              ),
              ListTile(
                title: const Text("Select Date"),
                subtitle: Text(selectedDate.toString().split(" ")[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  var picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() => selectedDate = picked);
                  }
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          saveExpense();
                        }
                      },
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Save Expense"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}