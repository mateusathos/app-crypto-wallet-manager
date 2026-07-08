import 'package:flutter/material.dart';

import '../models/cryptocurrency.dart';
import '../services/api_service.dart';
import '../services/cryptocurrency_service.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final CryptocurrencyService _cryptocurrencyService = CryptocurrencyService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Cryptocurrency>> _cryptocurrenciesFuture;

  @override
  void initState() {
    super.initState();
    _cryptocurrenciesFuture = _cryptocurrencyService.getCryptocurrencies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshCryptocurrencies() async {
    setState(() {
      _cryptocurrenciesFuture = _cryptocurrencyService.getCryptocurrencies();
    });

    await _cryptocurrenciesFuture;
  }

  List<Cryptocurrency> _filterCryptocurrencies(
    List<Cryptocurrency> cryptocurrencies,
  ) {
    final query = _searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      return cryptocurrencies;
    }

    return cryptocurrencies.where((crypto) {
      final name = crypto.name.toLowerCase();
      final symbol = crypto.symbol.toLowerCase();

      return name.contains(query) || symbol.contains(query);
    }).toList();
  }

  String _formatCurrency(double value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final integerPart = parts[0];
    final decimalPart = parts[1];

    final buffer = StringBuffer();

    for (int i = 0; i < integerPart.length; i++) {
      final positionFromEnd = integerPart.length - i;

      buffer.write(integerPart[i]);

      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }

    return 'R\$ ${buffer.toString()},$decimalPart';
  }

  String _formatPercentage(double value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  String _formatMarketCap(double value) {
    if (value >= 1000000000000) {
      return 'R\$ ${(value / 1000000000000).toStringAsFixed(2)} tri';
    }

    if (value >= 1000000000) {
      return 'R\$ ${(value / 1000000000).toStringAsFixed(2)} bi';
    }

    if (value >= 1000000) {
      return 'R\$ ${(value / 1000000).toStringAsFixed(2)} mi';
    }

    return _formatCurrency(value);
  }

  Widget _buildCryptoImage(Cryptocurrency crypto) {
    if (crypto.imageUrl == null || crypto.imageUrl!.isEmpty) {
      return CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Text(
          crypto.symbol.isNotEmpty ? crypto.symbol[0].toUpperCase() : '?',
        ),
      );
    }

    return CircleAvatar(
      backgroundColor: Colors.transparent,
      backgroundImage: NetworkImage(crypto.imageUrl!),
    );
  }

  Widget _buildDetailImage(Cryptocurrency crypto) {
    if (crypto.imageUrl == null || crypto.imageUrl!.isEmpty) {
      return CircleAvatar(
        radius: 32,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Text(
          crypto.symbol.isNotEmpty ? crypto.symbol[0].toUpperCase() : '?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      );
    }

    return CircleAvatar(
      radius: 32,
      backgroundColor: Colors.transparent,
      backgroundImage: NetworkImage(crypto.imageUrl!),
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(
            value,
            style: TextStyle(color: valueColor, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Future<void> _showCryptocurrencyDetails(Cryptocurrency crypto) async {
    final changeColor = crypto.isPositiveChange
        ? Theme.of(context).colorScheme.secondary
        : Theme.of(context).colorScheme.error;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildDetailImage(crypto),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            crypto.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            crypto.symbol.toUpperCase(),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildDetailRow(
                  label: 'Preço atual',
                  value: _formatCurrency(crypto.currentPrice),
                ),
                _buildDetailRow(
                  label: 'Variação 24h',
                  value: _formatPercentage(crypto.priceChangePercentage24h),
                  valueColor: changeColor,
                ),
                _buildDetailRow(
                  label: 'Market cap',
                  value: _formatMarketCap(crypto.currentMarketcap),
                ),
                _buildDetailRow(
                  label: 'Última atualização',
                  value: crypto.lastUpdatedFormatted.isEmpty
                      ? 'Não informado'
                      : crypto.lastUpdatedFormatted,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Fechar'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCryptoTile(Cryptocurrency crypto) {
    final changeColor = crypto.isPositiveChange
        ? Theme.of(context).colorScheme.secondary
        : Theme.of(context).colorScheme.error;

    return ListTile(
      onTap: () => _showCryptocurrencyDetails(crypto),
      leading: _buildCryptoImage(crypto),
      title: Text(
        crypto.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        crypto.symbol.toUpperCase(),
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _formatCurrency(crypto.currentPrice),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            _formatPercentage(crypto.priceChangePercentage24h),
            style: TextStyle(
              color: changeColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCryptoList(List<Cryptocurrency> cryptocurrencies) {
    final filteredCryptocurrencies = _filterCryptocurrencies(cryptocurrencies);

    return RefreshIndicator(
      onRefresh: _refreshCryptocurrencies,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Pesquisar criptomoeda',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
          ),
          if (filteredCryptocurrencies.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('Nenhuma criptomoeda encontrada.')),
            )
          else
            SliverList.separated(
              itemCount: filteredCryptocurrencies.length,
              separatorBuilder: (_, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return _buildCryptoTile(filteredCryptocurrencies[index]);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return FutureBuilder<List<Cryptocurrency>>(
      future: _cryptocurrenciesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          final error = snapshot.error;

          final message = error is ApiException
              ? error.message
              : 'Não foi possível carregar as criptomoedas.';

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _refreshCryptocurrencies,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
        }

        return _buildCryptoList(snapshot.data ?? []);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildBody();
  }
}
