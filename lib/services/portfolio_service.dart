import '../models/portfolio.dart';
import 'api_service.dart';

class PortfolioService {
  PortfolioService({
    ApiService? apiService,
  }) : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<List<Portfolio>> getPortfolios() async {
    final response = await _apiService.get('/api/portfolios');

    final data = response as Map<String, dynamic>;
    final portfoliosJson = data['portfolios'] as List<dynamic>? ?? [];

    return portfoliosJson
        .map((item) => Portfolio.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Portfolio> createPortfolio(String name) async {
    final response = await _apiService.post('/api/portfolios', {
      'name': name,
    });

    final data = response as Map<String, dynamic>;
    final portfolioJson = data['portfolio'] as Map<String, dynamic>;

    return Portfolio.fromJson(portfolioJson);
  }

  Future<void> createTransaction({
    required int portfolioId,
    required int cryptocurrencyId,
    required String type,
    required double quantity,
    required double price,
    required DateTime date,
  }) async {
    await _apiService.post('/api/portfolios/transactions', {
      'portfolio_id': portfolioId,
      'cryptocurrency_id': cryptocurrencyId,
      'type': type,
      'quantity': quantity,
      'price': price,
      'date': _formatDateForApi(date),
    });
  }

  String _formatDateForApi(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }
}