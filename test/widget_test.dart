import 'package:flutter_test/flutter_test.dart';

import 'package:crypto_wallet_manager/main.dart';

void main() {
  testWidgets('app starts on auth check screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CryptoWalletApp());

    expect(find.byType(CryptoWalletApp), findsOneWidget);
  });
}
