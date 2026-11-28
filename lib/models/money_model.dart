class Money {
  final int id;
  final String title;
  final String category;
  final double amount;
  final String expenseDate;

  Money({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.expenseDate,
  });

  factory Money.fromJson(Map<String, dynamic> json) {
    return Money(
      id: int.tryParse(json['id'].toString()) ?? 0,
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      expenseDate: (json['expenseDate'] ?? json['expense_date'] ?? '').toString(),
    );
  }
}