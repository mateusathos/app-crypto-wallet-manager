import 'package:flutter/material.dart';

import '../models/portfolio.dart';
import '../models/portfolio_summary.dart';
import '../models/transaction.dart';
import 'add_transaction_screen.dart';

class PortfolioDetailScreen extends StatefulWidget {
  const PortfolioDetailScreen({
    super.key,
    required this.portfolio,
  });

  final Portfolio portfolio;

  @override
  State<PortfolioDetailScreen> createState() => _PortfolioDetailScreenState();
}

class _PortfolioDetailScreenState extends State<PortfolioDetailScreen> {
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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day/$month/$year';
  }

  String _formatQuantity(double value) {
    var formatted = value.toStringAsFixed(8);

    while (formatted.contains('.') && formatted.endsWith('0')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }

    if (formatted.endsWith('.')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }

    return formatted;
  }

  Future<void> _openAddTransaction() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          portfolio: widget.portfolio,
        ),
      ),
    );

    if (created != true || !mounted) {
      return;
    }

    Navigator.of(context).pop(true);
  }

  Widget _buildCryptoImage({
    required String symbol,
    required String? imageUrl,
  }) {
    const radius = 14.0;

    if (imageUrl == null || imageUrl.isEmpty) {
      return CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Text(
          symbol.isNotEmpty ? symbol[0].toUpperCase() : '?',
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.transparent,
      backgroundImage: NetworkImage(imageUrl),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final profit = widget.portfolio.summary.profitTotal;
    final profitColor = profit >= 0
        ? Theme.of(context).colorScheme.secondary
        : Theme.of(context).colorScheme.error;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.portfolio.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              'Valor do portfólio',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              _formatCurrency(widget.portfolio.summary.value),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(
              'Lucro/prejuízo',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              '${_formatCurrency(profit)} (${_formatPercentage(widget.portfolio.summary.profitPercentage)})',
              style: TextStyle(
                color: profitColor,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryMetric(
                    label: 'Custo base',
                    value: _formatCurrency(widget.portfolio.summary.cost),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Transações',
                    value: '${widget.portfolio.transactions.length}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetTile(PortfolioAsset asset) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                _buildCryptoImage(
                  symbol: asset.symbol,
                  imageUrl: asset.imageUrl,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        asset.symbol.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatCurrency(asset.currentPrice),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatCurrency(asset.currentValue),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatQuantity(asset.quantity)} ${asset.symbol.toUpperCase()}',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssetsSection() {
    final assets = widget.portfolio.summary.actives;

    if (assets.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text('Nenhum ativo neste portfólio.'),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      'Ativo',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Text(
                      'Preço',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 5,
                    child: Text(
                      'Holdings',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ],
              ),
            ),
            for (final asset in assets) _buildAssetTile(asset),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    return ListView(
      children: [
        _buildSummaryCard(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            'Ativos',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        _buildAssetsSection(),
      ],
    );
  }

  Widget _buildTransactionTile(Transaction transaction) {
    final typeColor = transaction.isBuy
        ? Theme.of(context).colorScheme.secondary
        : Theme.of(context).colorScheme.error;

    final typeLabel = transaction.isBuy ? 'Compra' : 'Venda';
    final sign = transaction.isBuy ? '+' : '-';

    return ListTile(
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildCryptoImage(
            symbol: transaction.cryptocurrency.symbol,
            imageUrl: transaction.cryptocurrency.imageUrl,
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: CircleAvatar(
              radius: 10,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              child: Icon(
                transaction.isBuy ? Icons.add_circle : Icons.remove_circle,
                color: typeColor,
                size: 18,
              ),
            ),
          ),
        ],
      ),
      title: Text(
        '${transaction.cryptocurrency.symbol.toUpperCase()} • $typeLabel',
        style: TextStyle(
          color: typeColor,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        '${transaction.cryptocurrency.name} • ${_formatDate(transaction.date)}',
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '$sign ${_formatCurrency(transaction.total)}',
            style: TextStyle(
              color: typeColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_formatQuantity(transaction.quantity)} ${transaction.cryptocurrency.symbol.toUpperCase()}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab() {
    if (widget.portfolio.transactions.isEmpty) {
      return const Center(
        child: Text('Nenhuma transação cadastrada.'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: widget.portfolio.transactions.length,
      separatorBuilder: (_, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        return _buildTransactionTile(widget.portfolio.transactions[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.portfolio.name),
          actions: [
            IconButton(
              tooltip: 'Adicionar transação',
              onPressed: _openAddTransaction,
              icon: const Icon(Icons.add),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Visão geral'),
              Tab(text: 'Transações'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOverviewTab(),
            _buildTransactionsTab(),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
