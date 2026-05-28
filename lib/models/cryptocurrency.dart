class Cryptocurrency {
  const Cryptocurrency({
    required this.id,
    required this.name,
    required this.symbol,
    required this.coingeckoId,
    this.imageUrl,
    required this.currentPrice,
    required this.currentMarketcap,
    required this.priceChangePercentage24h,
    this.lastUpdated,
    required this.lastUpdatedFormatted,
  });

  final int id;
  final String name;
  final String symbol;
  final String coingeckoId;
  final String? imageUrl;
  final double currentPrice;
  final double currentMarketcap;
  final double priceChangePercentage24h;
  final DateTime? lastUpdated;
  final String lastUpdatedFormatted;

  bool get isPositiveChange => priceChangePercentage24h >= 0;

  factory Cryptocurrency.fromJson(Map<String, dynamic> json) {
    return Cryptocurrency(
      id: json['id'] as int,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
      coingeckoId: json['coingecko_id'] as String,
      imageUrl: json['image_url'] as String?,
      currentPrice: _toDouble(json['current_price']),
      currentMarketcap: _toDouble(json['current_marketcap']),
      priceChangePercentage24h: _toDouble(
        json['price_change_percentage_24h'],
      ),
      lastUpdated: _parseDate(json['last_updated']),
      lastUpdatedFormatted: json['last_updated_formatted'] as String? ?? '',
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

  static DateTime? _parseDate(dynamic value) {
    if (value is! String || value.isEmpty) {
      return null;
    }

    return DateTime.tryParse(value);
  }
}