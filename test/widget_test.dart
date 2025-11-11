import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:widget_fawaid/data/models/quote.dart';
import 'package:widget_fawaid/services/generative_background.dart';
import 'package:widget_fawaid/ui/widgets/quote_card.dart';

void main() {
  testWidgets('QuoteCard menampilkan teks dan sumber', (tester) async {
    final quote = Quote(
      text: 'Sesungguhnya sesudah kesulitan ada kemudahan.',
      source: 'Q.S. Al-Insyirah: 6',
    );
    final style = GenerativeBackgroundGenerator(random: Random(1)).next();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuoteCard(
            quote: quote,
            style: style,
            padding: const EdgeInsets.all(16),
          ),
        ),
      ),
    );

    expect(find.text(quote.text), findsOneWidget);
    expect(find.text(quote.source), findsOneWidget);
  });
}
