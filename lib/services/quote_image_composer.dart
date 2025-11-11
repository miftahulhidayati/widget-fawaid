import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:widgets_to_image/widgets_to_image.dart';

import '../data/models/quote.dart';
import 'generative_background.dart';

class QuoteImageComposer {
  QuoteImageComposer({this.filePrefix = 'quote_widget'});

  final String filePrefix;

  Future<File?> captureFromWidget({
    required WidgetsToImageController controller,
    double pixelRatio = 2.5,
  }) async {
    final bytes = await controller.capturePng(
      pixelRatio: pixelRatio,
      waitForAnimations: true,
    );
    if (bytes == null) {
      return null;
    }
    return _writeTemp(bytes);
  }

  Future<File> renderOffscreen({
    required Quote quote,
    required GenerativeBackgroundStyle style,
    Size size = const Size(800, 800),
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final rect = Offset.zero & size;

    final linearShader = ui.Gradient.linear(
      _alignmentToOffset(style.linearBegin, size),
      _alignmentToOffset(style.linearEnd, size),
      style.primaryColors,
    );

    canvas.drawRect(
      rect,
      Paint()..shader = linearShader,
    );

    final radialShader = ui.Gradient.radial(
      _alignmentToOffset(style.linearEnd, size),
      size.shortestSide * 0.9,
      style.secondaryColors
          .map((color) => color.withValues(alpha: 0.85))
          .toList(),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = radialShader
        ..blendMode = BlendMode.softLight,
    );

    final textPadding = 48.0;

    final quoteParagraph = _buildParagraph(
      quote.text,
      fontSize: 42,
      weight: FontWeight.w600,
      color: Colors.white,
      maxWidth: size.width - textPadding * 2,
    );
    canvas.drawParagraph(
      quoteParagraph,
      Offset(textPadding, textPadding),
    );

    final sourceParagraph = _buildParagraph(
      quote.source,
      fontSize: 26,
      weight: FontWeight.w500,
      color: Colors.white70,
      maxWidth: size.width - textPadding * 2,
      textAlign: TextAlign.right,
    );
    canvas.drawParagraph(
      sourceParagraph,
      Offset(
        textPadding,
        size.height - sourceParagraph.height - textPadding,
      ),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    return _writeTemp(bytes);
  }

  Future<File> _writeTemp(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/$filePrefix-${DateTime.now().millisecondsSinceEpoch}.png',
    );
    return file.writeAsBytes(bytes, flush: true);
  }

  ui.Offset _alignmentToOffset(Alignment alignment, Size size) {
    final dx = (alignment.x + 1) / 2 * size.width;
    final dy = (alignment.y + 1) / 2 * size.height;
    return ui.Offset(dx, dy);
  }

  ui.Paragraph _buildParagraph(
    String value, {
    required double fontSize,
    required FontWeight weight,
    required Color color,
    required double maxWidth,
    TextAlign textAlign = TextAlign.left,
  }) {
    final builder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: textAlign,
        maxLines: 8,
      ),
    )
      ..pushStyle(
        ui.TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          height: 1.35,
          fontFamily: 'Roboto',
        ),
      )
      ..addText(value);

    final paragraph = builder.build();
    paragraph.layout(
      ui.ParagraphConstraints(width: maxWidth),
    );
    return paragraph;
  }
}
