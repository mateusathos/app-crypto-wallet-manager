import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import 'market_screen.dart';
import 'portfolio_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.userEmail});

  final String userEmail;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();

  int _selectedIndex = 0;

  Future<void> _logout() async {
    await _authService.logout();

    if (!mounted) {
      return;
    }

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  IconData get _titleIcon {
    if (_selectedIndex == 0) {
      return Icons.show_chart;
    }

    return Icons.account_balance_wallet_outlined;
  }

  String get _title {
    if (_selectedIndex == 0) {
      return 'Mercado';
    }

    return 'Portfólios';
  }

  Widget get _selectedScreen {
    if (_selectedIndex == 0) {
      return const MarketScreen();
    }

    return const PortfolioScreen();
  }

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(_titleIcon, size: 22),
            const SizedBox(width: 8),
            Text(_title),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _selectedScreen,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Mercado'),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Portfólios',
          ),
        ],
      ),
    );
  }
}
