import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:acs314_project/configs/api.dart';
import 'package:acs314_project/controllers/usercontroller.dart';
import 'package:acs314_project/views/savings.dart';

final List<String> titles = [
  "Amount Available",
  "Amount Spent",
  "Amount Saved",
];

final List<IconData> iconData = [
  Icons.account_balance_wallet,
  Icons.shopping_cart,
  Icons.savings,
];

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final user = Get.find<UserController>();
  final List<String> keys = ["available", "spent", "saved"];
  Map<String, dynamic> totals = {};
  bool isLoading = true;

  double value(String key) => double.tryParse(totals[key].toString()) ?? 0;

  String money(double v) => "KSH ${v.toStringAsFixed(2)}";

  Future<void> fetchTotals() async {
    try {
      final response = await http
          .get(Uri.parse("$baseUrl/dashboard.php?user_id=${user.id.value}"))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);
      if (data["success"] == 1 && mounted) {
        setState(() => totals = Map<String, dynamic>.from(data["data"]));
        user.balance.value = value("total").toStringAsFixed(2);
      }
    } catch (e) {
      // keep zeros if the server can't be reached
    }
    if (mounted) setState(() => isLoading = false);

    // First time (total still 0): ask for it once per login
    if (mounted && value("total") == 0 && !user.askedTotal) {
      user.askedTotal = true;
      _showSetTotalDialog();
    }
  }

  Future<void> _showSetTotalDialog() async {
    final current = value("total");
    final controller = TextEditingController(
      text: current > 0 ? current.toStringAsFixed(2) : '',
    );

    final amount = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Total amount you have"),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixText: "KSH ",
            hintText: "e.g. 10000",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Later"),
          ),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(controller.text.trim());
              if (v == null || v < 0) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text("Enter a valid amount")),
                );
                return;
              }
              Navigator.pop(ctx, v);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
    controller.dispose();

    if (amount != null) await _saveTotal(amount);
  }

  Future<void> _saveTotal(double amount) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/set_balance.php"),
        body: {
          'user_id': user.id.value.toString(),
          'balance': amount.toString(),
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (!mounted) return;

      if (data["success"] == 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Total updated")),
        );
        await fetchTotals();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Could not save")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> _openSavings() async {
    await Get.to(() => const SavingsPage());
    if (mounted) fetchTotals(); // refresh the cards when coming back
  }

  @override
  void initState() {
    super.initState();
    fetchTotals();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Obx(
            () => Text(
              'Hello ${user.firstname.value}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
          ),
        ),

        // Total amount card with edit button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: const Icon(Icons.account_balance, color: Colors.blueAccent),
              title: const Text("Total amount I have"),
              subtitle: Text(
                money(value("total")),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                tooltip: "Change total",
                onPressed: _showSetTotalDialog,
              ),
            ),
          ),
        ),

        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : GridView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: titles.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemBuilder: (context, index) {
                    final v = value(keys[index]);
                    // Available turns red when you've spent more than you have
                    final overspent = index == 0 && v < 0;
                    final isSavedCard = index == 2;

                    return GestureDetector(
                      onTap: isSavedCard ? _openSavings : null,
                      child: Container(
                        decoration: BoxDecoration(
                          color: overspent ? Colors.red : Colors.green,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(iconData[index], size: 40, color: Colors.white),
                            const SizedBox(height: 8),
                            Text(
                              titles[index],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              money(v),
                              style: const TextStyle(color: Colors.white),
                            ),
                            if (isSavedCard)
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Text(
                                  "Tap to manage",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}