class Transaction {
  const Transaction({
    required this.id,
    required this.type,
    required this.quantity,
    required this.price,
    required this.date,
    required this.total,
    required this.cryptocurrency,
  });

  final int id;
  final String type;
  final double quantity;
  final double price;
  final DateTime date;
  final double total;
  final TransactionCryptocurrency cryptocurrency;

  bool get isBuy => type == 'compra';

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as int,
      type: json['type'] as String,
      quantity: _toDouble(json['quantity']),
      price: _toDouble(json['price']),
      date: DateTime.parse(json['date'] as String),
      total: _toDouble(json['total']),
      cryptocurrency: TransactionCryptocurrency.fromJson(
        json['cryptocurrency'] as Map<String, dynamic>,
      ),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is int) {
      return value.toDouble();
    }

    if (value is double) {
      return value;
    }

    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }

    return 0.0;
  }
}

class TransactionCryptocurrency {
  const TransactionCryptocurrency({
    required this.id,
    required this.name,
    required this.symbol,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String symbol;
  final String? imageUrl;

  factory TransactionCryptocurrency.fromJson(Map<String, dynamic> json) {
    return TransactionCryptocurrency(
      id: json['id'] as int,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
      imageUrl: json['image_url'] as String?,
    );
  }
}