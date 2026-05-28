import 'package:flutter/material.dart';

import '../models/portfolio.dart';
import '../services/api_service.dart';
import '../services/portfolio_service.dart';
import 'portfolio_detail_screen.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final PortfolioService _portfolioService = PortfolioService();

  late Future<List<Portfolio>> _portfoliosFuture;

  @override
  void initState() {
    super.initState();
    _portfoliosFuture = _portfolioService.getPortfolios();
  }

  Future<void> _refreshPortfolios() async {
    setState(() {
      _portfoliosFuture = _portfolioService.getPortfolios();
    });

    await _portfoliosFuture;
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

  Widget _buildProfitText(Portfolio portfolio) {
    final profit = portfolio.summary.profitTotal;
    final percentage = portfolio.summary.profitPercentage;
    final color = profit >= 0
        ? Theme.of(context).colorScheme.secondary
        : Theme.of(context).colorScheme.error;

    return Text(
      '${_formatCurrency(profit)} (${_formatPercentage(percentage)})',
      style: TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Future<void> _openPortfolioDetails(Portfolio portfolio) async {
    final shouldRefresh = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PortfolioDetailScreen(
          portfolio: portfolio,
        ),
      ),
    );

    if (shouldRefresh == true) {
      await _refreshPortfolios();
    }
  }

  Widget _buildPortfolioCard(Portfolio portfolio) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openPortfolioDetails(portfolio),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                portfolio.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Valor atual',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                _formatCurrency(portfolio.summary.value),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Lucro/prejuízo',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _buildProfitText(portfolio),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Transações: ${portfolio.transactions.length}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPortfolioList(List<Portfolio> portfolios) {
    if (portfolios.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshPortfolios,
        child: ListView(
          children: const [
            SizedBox(height: 160),
            Center(
              child: Text('Nenhum portfólio encontrado.'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshPortfolios,
      child: ListView.builder(
        itemCount: portfolios.length,
        itemBuilder: (context, index) {
          return _buildPortfolioCard(portfolios[index]);
        },
      ),
    );
  }

  Widget _buildBody() {
    return FutureBuilder<List<Portfolio>>(
      future: _portfoliosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          final error = snapshot.error;

          final message = error is ApiException
              ? error.message
              : 'Não foi possível carregar os portfólios.';

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _refreshPortfolios,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
        }

        return _buildPortfolioList(snapshot.data ?? []);
      },
    );
  }

  Future<void> _showCreatePortfolioDialog() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _CreatePortfolioDialog(),
    );

    if (name == null || name.isEmpty) {
      return;
    }

    try {
      await _portfolioService.createPortfolio(name);
      await _refreshPortfolios();
    } on ApiException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível criar o portfólio.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Seus portfólios',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: _showCreatePortfolioDialog,
                icon: const Icon(Icons.add),
                label: const Text('Novo'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _buildBody(),
        ),
      ],
    );
  }
}

class _CreatePortfolioDialog extends StatefulWidget {
  const _CreatePortfolioDialog();

  @override
  State<_CreatePortfolioDialog> createState() => _CreatePortfolioDialogState();
}

class _CreatePortfolioDialogState extends State<_CreatePortfolioDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();

    if (name.isEmpty) {
      return;
    }

    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Novo portfólio'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(
          labelText: 'Nome',
          hintText: 'Ex: Carteira principal',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Criar'),
        ),
      ],
    );
  }
}
