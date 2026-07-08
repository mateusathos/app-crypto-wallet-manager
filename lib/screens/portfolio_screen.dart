import 'package:flutter/material.dart';

import '../models/portfolio.dart';
import '../services/api_service.dart';
import '../services/portfolio_service.dart';
import '../utils/app_snack_bar.dart';
import '../utils/portfolio_icons.dart';
import 'portfolio_detail_screen.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final PortfolioService _portfolioService = PortfolioService();

  late Future<List<Portfolio>> _portfoliosFuture;
  bool _isCreatingPortfolio = false;
  int? _busyPortfolioId;

  @override
  void initState() {
    super.initState();
    _portfoliosFuture = _portfolioService.getPortfolios();
  }

  void _showMessage(String message) {
    showFloatingSnackBar(context, message);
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
      style: TextStyle(color: color, fontWeight: FontWeight.w600),
    );
  }

  Future<void> _openPortfolioDetails(Portfolio portfolio) async {
    final shouldRefresh = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PortfolioDetailScreen(portfolio: portfolio),
      ),
    );

    if (shouldRefresh == true) {
      await _refreshPortfolios();
    }
  }

  Future<void> _renamePortfolio(Portfolio portfolio) async {
    var typedName = portfolio.name;
    var selectedIcon = portfolio.icon;

    final result = await showDialog<_PortfolioFormResult>(
      context: context,
      builder: (context) {
        return _PortfolioFormDialog(
          title: 'Renomear portfólio',
          submitLabel: 'Salvar',
          initialName: portfolio.name,
          initialIcon: portfolio.icon,
        );
      },
    );

    if (result == null) {
      return;
    }

    typedName = result.name;
    selectedIcon = result.icon;

    if (typedName.isEmpty ||
        (typedName == portfolio.name && selectedIcon == portfolio.icon)) {
      return;
    }

    setState(() {
      _busyPortfolioId = portfolio.id;
    });

    try {
      await _portfolioService.renamePortfolio(
        portfolioId: portfolio.id,
        name: typedName,
        icon: selectedIcon,
      );
      await _refreshPortfolios();
      if (!mounted) return;

      _showMessage('Portfólio renomeado.');
    } on ApiException catch (error) {
      if (!mounted) return;

      _showMessage(error.message);
    } catch (_) {
      if (!mounted) return;

      _showMessage('Não foi possível renomear o portfólio.');
    } finally {
      if (mounted) {
        setState(() {
          _busyPortfolioId = null;
        });
      }
    }
  }

  Future<void> _confirmDeletePortfolio(Portfolio portfolio) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir portfólio'),
          content: Text(
            'Deseja excluir "${portfolio.name}"? Esta ação não pode ser desfeita.',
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
      _busyPortfolioId = portfolio.id;
    });

    try {
      await _portfolioService.deletePortfolio(portfolio.id);
      await _refreshPortfolios();
      if (!mounted) return;

      _showMessage('Portfólio excluído.');
    } on ApiException catch (error) {
      if (!mounted) return;

      _showMessage(error.message);
    } catch (_) {
      if (!mounted) return;

      _showMessage('Não foi possível excluir o portfólio.');
    } finally {
      if (mounted) {
        setState(() {
          _busyPortfolioId = null;
        });
      }
    }
  }

  Future<void> _handlePortfolioMenuAction(
    String action,
    Portfolio portfolio,
  ) async {
    if (action == 'rename') {
      await _renamePortfolio(portfolio);
    } else if (action == 'delete') {
      await _confirmDeletePortfolio(portfolio);
    }
  }

  Widget _buildPortfolioCard(Portfolio portfolio) {
    final isBusy = _busyPortfolioId == portfolio.id;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isBusy ? null : () => _openPortfolioDetails(portfolio),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    child: Icon(
                      portfolioIconData(portfolio.icon),
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      portfolio.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (isBusy)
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
                      onSelected: (action) {
                        _handlePortfolioMenuAction(action, portfolio);
                      },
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
              ),
              const SizedBox(height: 12),
              Text('Valor atual', style: Theme.of(context).textTheme.bodySmall),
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
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 120),
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Crie seu primeiro portfólio',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Organize suas criptomoedas em carteiras e acompanhe valor, lucro e transações.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isCreatingPortfolio
                  ? null
                  : _showCreatePortfolioDialog,
              icon: _isCreatingPortfolio
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
              label: Text(
                _isCreatingPortfolio ? 'Criando...' : 'Criar portfólio',
              ),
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
          return const Center(child: CircularProgressIndicator());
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
                  Text(message, textAlign: TextAlign.center),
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
    final result = await showDialog<_PortfolioFormResult>(
      context: context,
      builder: (_) => const _PortfolioFormDialog(
        title: 'Novo portfólio',
        submitLabel: 'Criar',
        initialName: '',
        initialIcon: 'wallet',
      ),
    );

    if (result == null || result.name.isEmpty) {
      return;
    }

    setState(() {
      _isCreatingPortfolio = true;
    });

    try {
      await _portfolioService.createPortfolio(
        name: result.name,
        icon: result.icon,
      );
      await _refreshPortfolios();
      if (!mounted) return;

      _showMessage('Portfólio criado.');
    } on ApiException catch (error) {
      if (!mounted) return;

      _showMessage(error.message);
    } catch (_) {
      if (!mounted) return;

      _showMessage('Não foi possível criar o portfólio.');
    } finally {
      if (mounted) {
        setState(() {
          _isCreatingPortfolio = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FilledButton.icon(
                onPressed: _isCreatingPortfolio
                    ? null
                    : _showCreatePortfolioDialog,
                icon: _isCreatingPortfolio
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: Text(_isCreatingPortfolio ? 'Criando...' : 'Novo'),
              ),
            ],
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }
}

class _PortfolioFormResult {
  const _PortfolioFormResult({required this.name, required this.icon});

  final String name;
  final String icon;
}

class _PortfolioFormDialog extends StatefulWidget {
  const _PortfolioFormDialog({
    required this.title,
    required this.submitLabel,
    required this.initialName,
    required this.initialIcon,
  });

  @override
  State<_PortfolioFormDialog> createState() => _PortfolioFormDialogState();

  final String title;
  final String submitLabel;
  final String initialName;
  final String initialIcon;
}

class _PortfolioFormDialogState extends State<_PortfolioFormDialog> {
  final TextEditingController _controller = TextEditingController();
  late String _selectedIcon;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialName;
    _selectedIcon = widget.initialIcon;
  }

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

    Navigator.of(
      context,
    ).pop(_PortfolioFormResult(name: name, icon: _selectedIcon));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Nome',
                hintText: 'Ex: Carteira principal',
              ),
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
        FilledButton(onPressed: _submit, child: Text(widget.submitLabel)),
      ],
    );
  }
}
