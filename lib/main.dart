import 'package:flutter/material.dart';

import 'screens/auth_check_screen.dart';

const Color _slate950 = Color(0xFF020617);
const Color _slate900 = Color(0xFF0F172A);
const Color _slate800 = Color(0xFF1E293B);
const Color _slate700 = Color(0xFF334155);
const Color _slate400 = Color(0xFF94A3B8);
const Color _slate200 = Color(0xFFE2E8F0);
const Color _indigo600 = Color(0xFF4F46E5);
const Color _indigo500 = Color(0xFF6366F1);
const Color _emerald400 = Color(0xFF34D399);
const Color _red500 = Color(0xFFEF4444);

void main() {
  runApp(const CryptoWalletApp());
}

class CryptoWalletApp extends StatelessWidget {
  const CryptoWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto Wallet Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: _indigo500,
          secondary: _emerald400,
          surface: _slate900,
          error: _red500,
          onPrimary: Colors.white,
          onSecondary: _slate950,
          onSurface: _slate200,
        ),
        scaffoldBackgroundColor: _slate950,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: _slate950,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: _slate900.withValues(alpha: 0.78),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _slate800),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: _slate800,
          thickness: 1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _slate900,
          labelStyle: const TextStyle(color: _slate400),
          hintStyle: const TextStyle(color: _slate400),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _slate700),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _indigo500, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _red500),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _red500, width: 2),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _indigo600,
            foregroundColor: Colors.white,
            disabledBackgroundColor: _slate800,
            disabledForegroundColor: _slate400,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: _indigo500,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _slate200,
            side: const BorderSide(color: _slate700),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _slate900,
          indicatorColor: _indigo600.withValues(alpha: 0.24),
          surfaceTintColor: Colors.transparent,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              color: selected ? _slate200 : _slate400,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? _indigo500 : _slate400,
            );
          }),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: _slate900,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _slate800),
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: _slate800,
          contentTextStyle: TextStyle(color: _slate200),
        ),
      ),
      home: const AuthCheckScreen(),
    );
  }
}
