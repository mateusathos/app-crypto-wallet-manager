import '../models/portfolio.dart';
import 'api_service.dart';

class PortfolioService {
  PortfolioService({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<List<Portfolio>> getPortfolios() async {
    final response = await _apiService.get('/api/portfolios');

    final data = response as Map<String, dynamic>;
    final portfoliosJson = data['portfolios'] as List<dynamic>? ?? [];

    return portfoliosJson
        .map((item) => Portfolio.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Portfolio> getPortfolio(int portfolioId) async {
    final portfolios = await getPortfolios();

    return portfolios.firstWhere(
      (portfolio) => portfolio.id == portfolioId,
      orElse: () => throw ApiException(
        message: 'Portfólio não encontrado.',
        statusCode: 404,
      ),
    );
  }

  Future<Portfolio> createPortfolio({
    required String name,
    required String icon,
  }) async {
    final response = await _apiService.post('/api/portfolios', {
      'name': name,
      'icon': icon,
    });

    final data = response as Map<String, dynamic>;
    final portfolioJson = data['portfolio'] as Map<String, dynamic>;

    return Portfolio.fromJson(portfolioJson);
  }

  Future<void> renamePortfolio({
    required int portfolioId,
    required String name,
    required String icon,
  }) async {
    await _apiService.patch('/api/portfolios/$portfolioId', {
      'name': name,
      'icon': icon,
    });
  }

  Future<void> deletePortfolio(int portfolioId) async {
    await _apiService.delete('/api/portfolios/$portfolioId');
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

  Future<void> updateTransaction({
    required int transactionId,
    required int cryptocurrencyId,
    required String type,
    required double quantity,
    required double price,
    required DateTime date,
  }) async {
    await _apiService.patch('/api/portfolios/transactions/$transactionId', {
      'cryptocurrency_id': cryptocurrencyId,
      'type': type,
      'quantity': quantity,
      'price': price,
      'date': _formatDateForApi(date),
    });
  }

  Future<void> deleteTransaction(int transactionId) async {
    await _apiService.delete('/api/portfolios/transactions/$transactionId');
  }

  String _formatDateForApi(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }
}
