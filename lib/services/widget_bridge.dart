import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';

import '../data/models/quote.dart';
import '../data/repositories/quote_repository.dart';
import 'generative_background.dart';
import 'quote_image_composer.dart';

class WidgetBridge {
  const WidgetBridge();

  static const _textKey = 'widget_quote_text';
  static const _sourceKey = 'widget_quote_source';
  static const _imageKey = 'widget_quote_image_path';

  static const androidProvider = 'QuoteWidgetProvider';
  static const iosWidgetFamily = 'QuoteWidget';

  Future<void> pushQuote({
    required Quote quote,
    required File image,
  }) async {
    await HomeWidget.saveWidgetData(_textKey, quote.text);
    await HomeWidget.saveWidgetData(_sourceKey, quote.source);
    await HomeWidget.saveWidgetData(_imageKey, image.path);

    await HomeWidget.updateWidget(
      name: androidProvider,
      iOSName: iosWidgetFamily,
    );
  }

  static Future<void> configureBackground() async {
    await HomeWidget.registerInteractivityCallback(interactivityCallback);
  }
}

@pragma('vm:entry-point')
Future<void> interactivityCallback(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = QuoteRepository();
  final generator = GenerativeBackgroundGenerator();
  final composer = QuoteImageComposer(filePrefix: 'widget_bg');
  final bridge = const WidgetBridge();

  try {
    final quote = await repository.fetchRandomQuote();
    final style = generator.next();
    final image = await composer.renderOffscreen(
      quote: quote,
      style: style,
    );
    await bridge.pushQuote(quote: quote, image: image);
  } catch (error) {
    debugPrint('Widget background update failed: $error');
  }
}
