class PortfolioSummary {
  const PortfolioSummary({
    required this.actives,
    required this.cost,
    required this.value,
    required this.unrealizedProfit,
    required this.realizedProfit,
    required this.profitTotal,
    required this.profitPercentage,
    required this.investedBase,
  });

  final List<PortfolioAsset> actives;
  final double cost;
  final double value;
  final double unrealizedProfit;
  final double realizedProfit;
  final double profitTotal;
  final double profitPercentage;
  final double investedBase;

  factory PortfolioSummary.fromJson(Map<String, dynamic> json) {
    final activesJson = json['actives'] as List<dynamic>? ?? [];

    return PortfolioSummary(
      actives: activesJson
          .map((item) => PortfolioAsset.fromJson(item as Map<String, dynamic>))
          .toList(),
      cost: _toDouble(json['cost']),
      value: _toDouble(json['value']),
      unrealizedProfit: _toDouble(json['unrealized_profit']),
      realizedProfit: _toDouble(json['realized_profit']),
      profitTotal: _toDouble(json['profit_total']),
      profitPercentage: _toDouble(json['profit_percentage']),
      investedBase: _toDouble(json['invested_base']),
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

class PortfolioAsset {
  const PortfolioAsset({
    required this.cryptocurrencyId,
    required this.name,
    required this.symbol,
    this.imageUrl,
    required this.quantity,
    required this.currentPrice,
    required this.averagePurchasePrice,
    required this.profitTotal,
    required this.totalBuyCost,
  });

  final int cryptocurrencyId;
  final String name;
  final String symbol;
  final String? imageUrl;
  final double quantity;
  final double currentPrice;
  final double averagePurchasePrice;
  final double profitTotal;
  final double totalBuyCost;

  double get currentValue => currentPrice * quantity;

  factory PortfolioAsset.fromJson(Map<String, dynamic> json) {
    return PortfolioAsset(
      cryptocurrencyId: json['cryptocurrency_id'] as int,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
      imageUrl: json['image_url'] as String?,
      quantity: PortfolioSummary._toDouble(json['quantity']),
      currentPrice: PortfolioSummary._toDouble(json['current_price']),
      averagePurchasePrice: PortfolioSummary._toDouble(
        json['average_purchase_price'],
      ),
      profitTotal: PortfolioSummary._toDouble(json['profit_total']),
      totalBuyCost: PortfolioSummary._toDouble(json['total_buy_cost']),
    );
  }
}
