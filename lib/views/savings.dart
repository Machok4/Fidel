import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:acs314_project/configs/api.dart';
import 'package:acs314_project/controllers/usercontroller.dart';

class SavingsPage extends StatefulWidget {
  final bool embedded; // true when used as a bottom-bar tab
  const SavingsPage({super.key, this.embedded = false});

  @override
  State<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<SavingsPage> {
  final user = Get.find<UserController>();
  List<Map<String, dynamic>> items = [];
  double total = 0;
  bool isLoading = true;
  String? errorMessage;

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> fetchSavings() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http
          .get(Uri.parse("$baseUrl/get_savings.php?user_id=${user.id.value}"))
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (!mounted) return;

      if (data["success"] != 1) {
        setState(() {
          isLoading = false;
          errorMessage = data["message"] ?? "Could not load savings";
        });
        return;
      }

      setState(() {
        items = List<Map<String, dynamic>>.from(data["data"]);
        total = double.tryParse(data["total"].toString()) ?? 0;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = "Error: $e";
      });
    }
  }

  Future<void> _showAddDialog() async {
    final goalController = TextEditingController();
    final amountController = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Add savings"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: goalController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: "What are you saving for?",
                hintText: "e.g. Emergency fund",
              ),
            ),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Amount",
                prefixText: "KSH ",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text.trim());
              if (goalController.text.trim().isEmpty ||
                  amount == null ||
                  amount <= 0) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text("Enter a goal and a valid amount")),
                );
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );

    final goal = goalController.text.trim();
    final amount = double.tryParse(amountController.text.trim()) ?? 0;
    goalController.dispose();
    amountController.dispose();

    if (ok == true) await _saveSavings(goal, amount);
  }

  Future<void> _saveSavings(String goal, double amount) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/save_savings.php"),
        body: {
          'user_id': user.id.value.toString(),
          'goal': goal,
          'amount': amount.toString(),
          'saved_date': DateTime.now().toIso8601String().split('T')[0],
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (!mounted) return;

      if (data["success"] == 1) {
        _message("Savings added");
        fetchSavings();
      } else {
        _message(data["message"] ?? "Could not save");
      }
    } catch (e) {
      if (!mounted) return;
      _message("Error: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchSavings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No app bar when used as a tab (the Home screen already has one)
      appBar: widget.embedded
          ? null
          : AppBar(
              title: const Text("Amount Saved"),
              backgroundColor: Colors.blueAccent,
              centerTitle: true,
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
          ),
        ],
      ),
    );
  }
}