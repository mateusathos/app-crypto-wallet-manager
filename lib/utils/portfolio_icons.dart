import 'package:flutter/material.dart';

const List<String> portfolioIconCodes = [
  'wallet',
  'trending-up',
  'shield',
  'rocket',
  'coins',
  'target',
  'bitcoin',
  'gem',
];

IconData portfolioIconData(String iconCode) {
  return switch (iconCode) {
    'trending-up' => Icons.trending_up,
    'shield' => Icons.shield_outlined,
    'rocket' => Icons.rocket_launch_outlined,
    'coins' => Icons.monetization_on_outlined,
    'target' => Icons.gps_fixed,
    'bitcoin' => Icons.currency_bitcoin,
    'gem' => Icons.diamond_outlined,
    _ => Icons.account_balance_wallet_outlined,
  };
}
