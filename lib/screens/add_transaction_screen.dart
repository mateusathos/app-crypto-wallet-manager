import 'package:flutter/material.dart';

import '../models/cryptocurrency.dart';
import '../models/portfolio.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';
import '../services/cryptocurrency_service.dart';
import '../services/portfolio_service.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({
    super.key,
    required this.portfolio,
    this.transaction,
  });

  final Portfolio portfolio;
  final Transaction? transaction;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final CryptocurrencyService _cryptocurrencyService = CryptocurrencyService();
  final PortfolioService _portfolioService = PortfolioService();

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  late Future<List<Cryptocurrency>> _cryptocurrenciesFuture;

  Cryptocurrency? _selectedCryptocurrency;
  String _selectedType = 'compra';
  DateTime _selectedDate = DateTime.now();

  bool _saving = false;
  String? _errorMessage;
  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;

    _quantityController.addListener(_refreshEstimatedTotal);
    _priceController.addListener(_refreshEstimatedTotal);

    if (transaction != null) {
      _selectedType = transaction.type;
      _selectedDate = transaction.date;
      _quantityController.text = transaction.quantity.toString();
      _priceController.text = transaction.price.toString();
    }

    _cryptocurrenciesFuture = _cryptocurrencyService.getCryptocurrencies().then(
      (cryptocurrencies) {
        if (transaction != null) {
          for (final crypto in cryptocurrencies) {
            if (crypto.id == transaction.cryptocurrency.id) {
              _selectedCryptocurrency = crypto;
              break;
            }
          }
        }

        return cryptocurrencies;
      },
    );
  }

  @override
  void dispose() {
    _quantityController.removeListener(_refreshEstimatedTotal);
    _priceController.removeListener(_refreshEstimatedTotal);
    _searchController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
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

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
    );

    if (date == null) {
      return;
    }

    setState(() {
      _selectedDate = date;
    });
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day/$month/$year';
  }

  double? _parseNumber(String value) {
    final normalized = value.replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  void _refreshEstimatedTotal() {
    if (mounted) {
      setState(() {});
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

  double? get _estimatedTotal {
    final quantity = _parseNumber(_quantityController.text);
    final price = _parseNumber(_priceController.text);

    if (quantity == null || quantity <= 0 || price == null || price <= 0) {
      return null;
    }

    return quantity * price;
  }

  void _selectCryptocurrency(Cryptocurrency crypto) {
    setState(() {
      _selectedCryptocurrency = crypto;
      _priceController.text = crypto.currentPrice.toStringAsFixed(2);
      _errorMessage = null;
    });
  }

  Future<void> _submit() async {
    final cryptocurrency = _selectedCryptocurrency;
    final quantity = _parseNumber(_quantityController.text);
    final price = _parseNumber(_priceController.text);

    if (cryptocurrency == null) {
      setState(() {
        _errorMessage = 'Selecione uma criptomoeda.';
      });
      return;
    }

    if (quantity == null || quantity <= 0) {
      setState(() {
        _errorMessage = 'Informe uma quantidade válida.';
      });
      return;
    }

    if (price == null || price <= 0) {
      setState(() {
        _errorMessage = 'Informe um preço válido.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      if (_isEditing) {
        await _portfolioService.updateTransaction(
          transactionId: widget.transaction!.id,
          cryptocurrencyId: cryptocurrency.id,
          type: _selectedType,
          quantity: quantity,
          price: price,
          date: _selectedDate,
        );
      } else {
        await _portfolioService.createTransaction(
          portfolioId: widget.portfolio.id,
          cryptocurrencyId: cryptocurrency.id,
          type: _selectedType,
          quantity: quantity,
          price: price,
          date: _selectedDate,
        );
      }

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Não foi possível adicionar a transação.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Widget _buildAssetSelector(List<Cryptocurrency> cryptocurrencies) {
    final filteredCryptocurrencies = _filterCryptocurrencies(cryptocurrencies);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Pesquisar ativo',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: filteredCryptocurrencies.isEmpty
              ? const Center(child: Text('Nenhum ativo encontrado.'))
              : ListView.separated(
                  itemCount: filteredCryptocurrencies.length,
                  separatorBuilder: (_, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final crypto = filteredCryptocurrencies[index];

                    return ListTile(
                      leading: _buildCryptoImage(crypto),
                      title: Text(
                        crypto.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(crypto.symbol.toUpperCase()),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _selectCryptocurrency(crypto);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    final selectedColor = _selectedType == 'venda'
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.secondary;

    return SegmentedButton<String>(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return selectedColor;
          }

          return null;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }

          return null;
        }),
        iconColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }

          return null;
        }),
      ),
      segments: const [
        ButtonSegment(
          value: 'compra',
          label: Text('Compra'),
          icon: Icon(Icons.arrow_downward),
        ),
        ButtonSegment(
          value: 'venda',
          label: Text('Venda'),
          icon: Icon(Icons.arrow_upward),
        ),
      ],
      selected: {_selectedType},
      onSelectionChanged: _saving
          ? null
          : (selection) {
              setState(() {
                _selectedType = selection.first;
              });
            },
    );
  }

  Widget _buildSelectedAssetCard() {
    final crypto = _selectedCryptocurrency!;

    return Card(
      child: ListTile(
        leading: _buildCryptoImage(crypto),
        title: Text(
          crypto.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(crypto.symbol.toUpperCase()),
        trailing: TextButton(
          onPressed: _saving
              ? null
              : () {
                  setState(() {
                    _selectedCryptocurrency = null;
                    _errorMessage = null;
                  });
                },
          child: const Text('Trocar'),
        ),
      ),
    );
  }

  Widget _buildEstimatedTotalCard() {
    final total = _estimatedTotal;
    final isSell = _selectedType == 'venda';
    final color = isSell
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.secondary;

    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              isSell ? Icons.arrow_upward : Icons.arrow_downward,
              color: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total estimado',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    total == null
                        ? 'Informe quantidade e preço'
                        : _formatCurrency(total),
                    style: TextStyle(
                      color: total == null ? null : color,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          widget.portfolio.name,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        _buildSelectedAssetCard(),
        const SizedBox(height: 16),
        _buildTypeSelector(),
        const SizedBox(height: 16),
        TextField(
          controller: _quantityController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Quantidade'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _priceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Preço por moeda',
            prefixText: 'R\$ ',
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _saving ? null : _selectDate,
          icon: const Icon(Icons.calendar_today),
          label: Text(_formatDate(_selectedDate)),
        ),
        const SizedBox(height: 16),
        _buildEstimatedTotalCard(),
        const SizedBox(height: 16),
        if (_errorMessage != null) ...[
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 12),
        ],
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(
            _saving
                ? 'Salvando...'
                : _isEditing
                ? 'Salvar alterações'
                : 'Adicionar transação',
          ),
        ),
      ],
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
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Não foi possível carregar as criptomoedas.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final cryptocurrencies = snapshot.data ?? [];

        if (_selectedCryptocurrency == null) {
          return _buildAssetSelector(cryptocurrencies);
        }

        return _buildForm();
      },
    );
  }

  String get _title {
    if (_selectedCryptocurrency == null) {
      return 'Selecionar ativo';
    }

    return _isEditing ? 'Editar transação' : 'Adicionar transação';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: _buildBody(),
    );
  }
}
