import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../data/repositories/quote_repository.dart';
import 'generative_background.dart';
import 'quote_image_composer.dart';
import 'widget_bridge.dart';

class BackgroundScheduler {
  const BackgroundScheduler();

  static const periodicTask = 'quote_widget_periodic';

  Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher);
  }

  Future<void> schedulePeriodicUpdates() async {
    await Workmanager().registerPeriodicTask(
      periodicTask,
      periodicTask,
      frequency: const Duration(hours: 3),
      constraints: Constraints(
        networkType: NetworkType.notRequired,
        requiresCharging: false,
      ),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      initialDelay: const Duration(minutes: 15),
      backoffPolicy: BackoffPolicy.linear,
      backoffPolicyDelay: const Duration(minutes: 15),
    );
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    final repository = QuoteRepository();
    final generator = GenerativeBackgroundGenerator();
    final composer = QuoteImageComposer(filePrefix: 'wm');
    final bridge = const WidgetBridge();

    try {
      final quote = await repository.fetchRandomQuote();
      final style = generator.next();
      final image = await composer.renderOffscreen(
        quote: quote,
        style: style,
        size: const Size(800, 800),
      );
      await bridge.pushQuote(quote: quote, image: image);
      return true;
    } catch (error) {
      debugPrint('Workmanager task failed: $error');
      return false;
    }
  });
}
