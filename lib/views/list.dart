import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:acs314_project/configs/api.dart';
import 'package:acs314_project/controllers/usercontroller.dart';
import 'package:acs314_project/models/money_model.dart';

class ListPage extends StatefulWidget {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  List<Money> expenses = [];
  bool isLoading = true;
  String? errorMessage;

  Future<void> fetchExpenses() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final userId = Get.find<UserController>().id.value;
      final response = await http
          .get(Uri.parse("$baseUrl/get_expenses.php?user_id=$userId"))
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (!mounted) return;

      if (data["success"] != 1) {
        setState(() {
          isLoading = false;
          errorMessage = data["message"] ?? "Could not load expenses";
        });
        return;
      }

      setState(() {
        expenses = (data["data"] as List)
            .map((item) => Money.fromJson(item))
            .toList();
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

  @override
  void initState() {
    super.initState();
    fetchExpenses();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: fetchExpenses,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    if (expenses.isEmpty) {
      return const Center(child: Text("No expenses found"));
    }

    return RefreshIndicator(
      onRefresh: fetchExpenses,
      child: ListView.builder(
        itemCount: expenses.length,
        itemBuilder: (context, index) {
          final item = expenses[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  item.category.isEmpty ? '?' : item.category[0].toUpperCase(),
                ),
              ),
              title: Text(item.title),
              subtitle: Text("${item.category} | ${item.expenseDate}"),
              trailing: Text(
                "KSH ${item.amount.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}