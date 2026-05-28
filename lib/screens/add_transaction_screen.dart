import 'package:flutter/material.dart';

import '../models/cryptocurrency.dart';
import '../models/portfolio.dart';
import '../services/api_service.dart';
import '../services/cryptocurrency_service.dart';
import '../services/portfolio_service.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({
    super.key,
    required this.portfolio,
  });

  final Portfolio portfolio;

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

  @override
  void initState() {
    super.initState();
    _cryptocurrenciesFuture = _cryptocurrencyService.getCryptocurrencies();
  }

  @override
  void dispose() {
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
      await _portfolioService.createTransaction(
        portfolioId: widget.portfolio.id,
        cryptocurrencyId: cryptocurrency.id,
        type: _selectedType,
        quantity: quantity,
        price: price,
        date: _selectedDate,
      );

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
              ? const Center(
                  child: Text('Nenhum ativo encontrado.'),
                )
              : ListView.separated(
                  itemCount: filteredCryptocurrencies.length,
                  separatorBuilder: (_, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final crypto = filteredCryptocurrencies[index];

                    return ListTile(
                      leading: _buildCryptoImage(crypto),
                      title: Text(
                        crypto.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(crypto.symbol.toUpperCase()),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        setState(() {
                          _selectedCryptocurrency = crypto;
                        });
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return SegmentedButton<String>(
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
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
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
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          decoration: const InputDecoration(
            labelText: 'Quantidade',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _priceController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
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
        if (_errorMessage != null) ...[
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: 12),
        ],
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? 'Salvando...' : 'Adicionar transação'),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return FutureBuilder<List<Cryptocurrency>>(
      future: _cryptocurrenciesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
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

    return 'Adicionar transação';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
      ),
      body: _buildBody(),
    );
  }
}