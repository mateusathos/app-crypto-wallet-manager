import 'package:flutter/material.dart';

import '../models/portfolio.dart';
import '../models/portfolio_summary.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';
import '../services/portfolio_service.dart';
import '../utils/app_snack_bar.dart';
import '../utils/portfolio_icons.dart';
import 'add_transaction_screen.dart';

class PortfolioDetailScreen extends StatefulWidget {
  const PortfolioDetailScreen({super.key, required this.portfolio});

  final Portfolio portfolio;

  @override
  State<PortfolioDetailScreen> createState() => _PortfolioDetailScreenState();
}

class _PortfolioDetailScreenState extends State<PortfolioDetailScreen>
    with SingleTickerProviderStateMixin {
  final PortfolioService _portfolioService = PortfolioService();
  late Portfolio _portfolio;
  late TabController _tabController;
  bool _hasChanges = false;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();

    _portfolio = widget.portfolio;
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshPortfolio({bool openTransactionsTab = false}) async {
    setState(() {
      _isRefreshing = true;
    });

    try {
      final updatedPortfolio = await _portfolioService.getPortfolio(
        _portfolio.id,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _portfolio = updatedPortfolio;
        _hasChanges = true;
        _isRefreshing = false;
      });

      if (openTransactionsTab) {
        _tabController.animateTo(1);
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isRefreshing = false;
      });

      _showMessage(error.message);
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isRefreshing = false;
      });

      _showMessage('Não foi possível atualizar o portfólio.');
    }
  }

  void _closeScreen() {
    Navigator.of(context).pop(_hasChanges);
  }

  void _showMessage(String message) {
    showFloatingSnackBar(context, message);
  }

  Future<void> _renamePortfolio() async {
    var typedName = _portfolio.name;
    var selectedIcon = _portfolio.icon;

    final result = await showDialog<_PortfolioEditResult>(
      context: context,
      builder: (context) {
        return _PortfolioEditDialog(
          initialName: _portfolio.name,
          initialIcon: _portfolio.icon,
        );
      },
    );

    if (result == null) {
      return;
    }

    typedName = result.name;
    selectedIcon = result.icon;

    if (typedName.isEmpty ||
        (typedName == _portfolio.name && selectedIcon == _portfolio.icon)) {
      return;
    }

    setState(() {
      _isRefreshing = true;
    });

    try {
      await _portfolioService.renamePortfolio(
        portfolioId: _portfolio.id,
        name: typedName,
        icon: selectedIcon,
      );

      await _refreshPortfolio();
      if (!mounted) {
        return;
      }

      _showMessage('Portfólio renomeado.');
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isRefreshing = false;
      });

      _showMessage(error.message);
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isRefreshing = false;
      });

      _showMessage('Não foi possível renomear o portfólio.');
    }
  }

  Future<void> _confirmDeletePortfolio() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir portfólio'),
          content: Text(
            'Deseja excluir "${_portfolio.name}"? Esta ação não pode ser desfeita.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _isRefreshing = true;
    });

    try {
      await _portfolioService.deletePortfolio(_portfolio.id);

      if (!mounted) {
        return;
      }

      _showMessage('Portfólio excluído.');
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isRefreshing = false;
      });

      _showMessage(error.message);
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isRefreshing = false;
      });

      _showMessage('Não foi possível excluir o portfólio.');
    }
  }

  Future<void> _handlePortfolioMenuAction(String action) async {
    if (action == 'rename') {
      await _renamePortfolio();
    } else if (action == 'delete') {
      await _confirmDeletePortfolio();
    }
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
        builder: (_) => AddTransactionScreen(portfolio: _portfolio),
      ),
    );

    if (created != true || !mounted) {
      return;
    }

    await _refreshPortfolio(openTransactionsTab: true);
    if (!mounted) {
      return;
    }

    _showMessage('Transação adicionada.');
  }

  Future<void> _openEditTransaction(Transaction transaction) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          portfolio: _portfolio,
          transaction: transaction,
        ),
      ),
    );

    if (updated != true || !mounted) {
      return;
    }

    await _refreshPortfolio(openTransactionsTab: true);
    if (!mounted) {
      return;
    }

    _showMessage('Transação editada.');
  }

  Future<void> _confirmDeleteTransaction(Transaction transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remover transação'),
          content: const Text(
            'Esta ação não pode ser desfeita. Deseja remover esta transação?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Remover'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _portfolioService.deleteTransaction(transaction.id);

      if (!mounted) {
        return;
      }

      await _refreshPortfolio(openTransactionsTab: true);
      if (!mounted) {
        return;
      }

      _showMessage('Transação removida.');
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      _showMessage(error.message);
    } catch (_) {
      if (!mounted) {
        return;
      }

      _showMessage('Não foi possível remover a transação.');
    }
  }

  Widget _buildCryptoImage({
    required String symbol,
    required String? imageUrl,
  }) {
    const radius = 14.0;

    if (imageUrl == null || imageUrl.isEmpty) {
      return CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Text(symbol.isNotEmpty ? symbol[0].toUpperCase() : '?'),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.transparent,
      backgroundImage: NetworkImage(imageUrl),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final profit = _portfolio.summary.profitTotal;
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
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  child: Icon(
                    portfolioIconData(_portfolio.icon),
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _portfolio.name,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Valor do portfólio',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              _formatCurrency(_portfolio.summary.value),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(
              'Lucro/prejuízo',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              '${_formatCurrency(profit)} (${_formatPercentage(_portfolio.summary.profitPercentage)})',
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
                    value: _formatCurrency(_portfolio.summary.cost),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Transações',
                    value: '${_portfolio.transactions.length}',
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
                Text('', style: Theme.of(context).textTheme.bodySmall),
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
    final assets = _portfolio.summary.actives;

    if (assets.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('Nenhum ativo neste portfólio.')),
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
    return RefreshIndicator(
      onRefresh: _refreshPortfolio,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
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
      ),
    );
  }

  Widget _buildTransactionTile(Transaction transaction) {
    final typeColor = transaction.isBuy
        ? Theme.of(context).colorScheme.secondary
        : Theme.of(context).colorScheme.error;

    final typeLabel = transaction.isBuy ? 'Compra' : 'Venda';
    final sign = transaction.isBuy ? '+' : '-';

    return ListTile(
      onTap: () => _showTransactionActions(transaction),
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
        style: TextStyle(color: typeColor, fontWeight: FontWeight.w700),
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
            style: TextStyle(color: typeColor, fontWeight: FontWeight.w700),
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

  Future<void> _showTransactionActions(Transaction transaction) async {
    final typeColor = transaction.isBuy
        ? Theme.of(context).colorScheme.secondary
        : Theme.of(context).colorScheme.error;
    final typeLabel = transaction.isBuy ? 'Compra' : 'Venda';
    final sign = transaction.isBuy ? '+' : '-';

    final action = await showModalBottomSheet<String>(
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
                    _buildCryptoImage(
                      symbol: transaction.cryptocurrency.symbol,
                      imageUrl: transaction.cryptocurrency.imageUrl,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transaction.cryptocurrency.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            transaction.cryptocurrency.symbol.toUpperCase(),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      typeLabel,
                      style: TextStyle(
                        color: typeColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _TransactionInfoRow(
                  label: 'Data',
                  value: _formatDate(transaction.date),
                ),
                _TransactionInfoRow(
                  label: 'Quantidade',
                  value:
                      '${_formatQuantity(transaction.quantity)} ${transaction.cryptocurrency.symbol.toUpperCase()}',
                ),
                _TransactionInfoRow(
                  label: 'Preço por moeda',
                  value: _formatCurrency(transaction.price),
                ),
                _TransactionInfoRow(
                  label: 'Total',
                  value: '$sign ${_formatCurrency(transaction.total)}',
                  valueColor: typeColor,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop('edit');
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Editar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop('delete');
                        },
                        icon: const Icon(Icons.delete),
                        label: const Text('Remover'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) {
      return;
    }

    if (action == 'edit') {
      await _openEditTransaction(transaction);
    } else if (action == 'delete') {
      await _confirmDeleteTransaction(transaction);
    }
  }

  Widget _buildTransactionsTab() {
    if (_portfolio.transactions.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _refreshPortfolio(openTransactionsTab: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 180),
            Center(child: Text('Nenhuma transação cadastrada.')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refreshPortfolio(openTransactionsTab: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _portfolio.transactions.length,
        separatorBuilder: (_, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          return _buildTransactionTile(_portfolio.transactions[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }

        _closeScreen();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _closeScreen),
          title: Row(
            children: [
              Icon(portfolioIconData(_portfolio.icon), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(_portfolio.name, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          actions: [
            if (_isRefreshing)
              const SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else
              PopupMenuButton<String>(
                tooltip: 'Opções do portfólio',
                onSelected: _handlePortfolioMenuAction,
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'rename',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Renomear'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete),
                      title: Text('Excluir'),
                    ),
                  ),
                ],
                icon: const Icon(Icons.more_vert),
              ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: const [
              Tab(text: 'Visão geral'),
              Tab(text: 'Transações'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [_buildOverviewTab(), _buildTransactionsTab()],
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Adicionar transação',
          onPressed: _isRefreshing ? null : _openAddTransaction,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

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
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _TransactionInfoRow extends StatelessWidget {
  const _TransactionInfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
}

class _PortfolioEditResult {
  const _PortfolioEditResult({required this.name, required this.icon});

  final String name;
  final String icon;
}

class _PortfolioEditDialog extends StatefulWidget {
  const _PortfolioEditDialog({
    required this.initialName,
    required this.initialIcon,
  });

  final String initialName;
  final String initialIcon;

  @override
  State<_PortfolioEditDialog> createState() => _PortfolioEditDialogState();
}

class _PortfolioEditDialogState extends State<_PortfolioEditDialog> {
  late String _name;
  late String _selectedIcon;

  @override
  void initState() {
    super.initState();
    _name = widget.initialName;
    _selectedIcon = widget.initialIcon;
  }

  void _submit() {
    final name = _name.trim();

    if (name.isEmpty) {
      return;
    }

    Navigator.of(
      context,
    ).pop(_PortfolioEditResult(name: name, icon: _selectedIcon));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Renomear portfólio'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              initialValue: widget.initialName,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nome do portfólio'),
              textInputAction: TextInputAction.done,
              onChanged: (value) {
                _name = value;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            Text('Ícone', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final iconCode in portfolioIconCodes)
                  ChoiceChip(
                    selected: _selectedIcon == iconCode,
                    label: Icon(portfolioIconData(iconCode), size: 20),
                    onSelected: (_) {
                      setState(() {
                        _selectedIcon = iconCode;
                      });
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Salvar')),
      ],
    );
  }
}
