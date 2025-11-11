import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:widgets_to_image/widgets_to_image.dart';

import 'data/db/quotes_database.dart';
import 'data/models/quote.dart';
import 'data/repositories/quote_repository.dart';
import 'services/background_scheduler.dart';
import 'services/generative_background.dart';
import 'services/quote_image_composer.dart';
import 'services/widget_bridge.dart';
import 'ui/widgets/quote_card.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Make sure the database exists and is seeded before the UI starts.
  await QuotesDatabase.instance.database;

  await WidgetBridge.configureBackground();
  final scheduler = BackgroundScheduler();
  await scheduler.initialize();
  await scheduler.schedulePeriodicUpdates();

  runApp(const WidgetFawaidApp());
}

class WidgetFawaidApp extends StatelessWidget {
  const WidgetFawaidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Widget Fawaid',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF114B5F),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const QuoteScreen(),
    );
  }
}

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  final _repository = QuoteRepository();
  final _generator = GenerativeBackgroundGenerator();
  final _imageComposer = QuoteImageComposer();
  final _widgetBridge = const WidgetBridge();
  final _controller = WidgetsToImageController();

  Quote? _quote;
  GenerativeBackgroundStyle? _style;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshQuote());
  }

  Future<void> _refreshQuote() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final quote = await _repository.fetchRandomQuote();
      final style = _generator.next();
      if (!mounted) return;
      setState(() {
        _quote = quote;
        _style = style;
        _loading = false;
      });
      await _syncWidget(quote, style);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gagal mengambil quote: $error';
      });
    }
  }

  Future<void> _syncWidget(
    Quote quote,
    GenerativeBackgroundStyle style,
  ) async {
    try {
      await WidgetsBinding.instance.endOfFrame;
      File? image = await _imageComposer.captureFromWidget(
        controller: _controller,
      );
      image ??= await _imageComposer.renderOffscreen(
        quote: quote,
        style: style,
      );
      await _widgetBridge.pushQuote(quote: quote, image: image);
    } catch (error, stackTrace) {
      debugPrint('Failed to push widget: $error');
      debugPrint('$stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quote;
    final style = _style;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Widget Fawaid'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Quote baru',
            onPressed: _loading ? null : _refreshQuote,
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : quote == null || style == null
                  ? _ErrorState(
                      message: _error ?? 'Tidak ada data quote.',
                      onRetry: _refreshQuote,
                    )
                  : _QuoteContent(
                      controller: _controller,
                      quote: quote,
                      style: style,
                    ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _refreshQuote,
        icon: const Icon(Icons.autorenew),
        label: const Text('Quote Baru'),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _QuoteContent extends StatelessWidget {
  const _QuoteContent({
    required this.controller,
    required this.quote,
    required this.style,
  });

  final WidgetsToImageController controller;
  final Quote quote;
  final GenerativeBackgroundStyle style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide * 0.9;
        return Center(
          child: WidgetsToImage(
            controller: controller,
            child: SizedBox(
              width: side,
              height: side,
              child: QuoteCard(
                quote: quote,
                style: style,
                padding: const EdgeInsets.all(36),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}

