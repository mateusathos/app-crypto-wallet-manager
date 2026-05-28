import '../models/cryptocurrency.dart';
import 'api_service.dart';

class CryptocurrencyService {
  CryptocurrencyService({
    ApiService? apiService,
  }) : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<List<Cryptocurrency>> getCryptocurrencies() async {
    final response = await _apiService.get('/api/cryptocurrencies');

    final data = response as Map<String, dynamic>;
    final cryptocurrenciesJson =
        data['cryptocurrencies'] as List<dynamic>? ?? [];

    return cryptocurrenciesJson
        .map((item) => Cryptocurrency.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}