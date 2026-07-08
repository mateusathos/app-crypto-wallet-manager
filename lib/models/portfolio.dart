import 'portfolio_summary.dart';
import 'transaction.dart';

class Portfolio {
  const Portfolio({
    required this.id,
    required this.name,
    required this.icon,
    required this.summary,
    required this.transactions,
  });

  final int id;
  final String name;
  final String icon;
  final PortfolioSummary summary;
  final List<Transaction> transactions;

  factory Portfolio.fromJson(Map<String, dynamic> json) {
    final transactionsJson = json['transactions'] as List<dynamic>? ?? [];

    return Portfolio(
      id: json['id'] as int,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'wallet',
      summary: PortfolioSummary.fromJson(
        json['summary'] as Map<String, dynamic>,
      ),
      transactions: transactionsJson
          .map((item) => Transaction.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
