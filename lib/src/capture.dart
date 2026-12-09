import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Renders [widget] off screen at [size] logical pixels and returns PNG bytes.
///
/// The image is `size * pixelRatio` physical pixels. When [context] is given,
/// its themes, text direction and media query are carried over, so the widget
/// looks the way it would inside your app.
Future<Uint8List> renderWidgetToPng(
  Widget widget, {
  required Size size,
  required double pixelRatio,
  BuildContext? context,
  Duration delay = Duration.zero,
}) async {
  final dispatcher = WidgetsBinding.instance.platformDispatcher;
  final view = context != null
      ? View.of(context)
      : dispatcher.implicitView ?? dispatcher.views.first;

  var child = widget;
  if (context != null) {
    if (_isNoMaterialFallback(DefaultTextStyle.of(context).style)) {
      // The context sits above any Material (typically a State's own context,
      // outside its Scaffold), so its text style is MaterialApp's red text
      // with yellow double underlines. Don't paint that into a story.
      child = DefaultTextStyle(style: const TextStyle(), child: child);
    }
    child = InheritedTheme.captureAll(context, child);
  }
  final mediaQuery =
      (context != null ? MediaQuery.maybeOf(context) : null) ??
      MediaQueryData.fromView(view);
  child = MediaQuery(
    data: mediaQuery.copyWith(
      size: size,
      devicePixelRatio: pixelRatio,
      padding: EdgeInsets.zero,
      viewPadding: EdgeInsets.zero,
      viewInsets: EdgeInsets.zero,
    ),
    child: Directionality(
      textDirection:
          (context != null ? Directionality.maybeOf(context) : null) ??
          TextDirection.ltr,
      child: child,
    ),
  );

  final boundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: view,
    child: boundary, // tight constraints: the widget fills [size]
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(size),
      physicalConstraints: BoxConstraints.tight(size * pixelRatio),
      devicePixelRatio: pixelRatio,
    ),
  );
  final pipelineOwner = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();

  final focusManager = FocusManager();
  final buildOwner = BuildOwner(focusManager: focusManager);
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: child,
  ).attachToRenderTree(buildOwner);

  void drawFrame() {
    buildOwner
      ..buildScope(root)
      ..finalizeTree();
    pipelineOwner
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
  }

  try {
    drawFrame();
    if (delay > Duration.zero) {
      // Images and fonts decode asynchronously; give them a moment and draw
      // again so they end up in the picture.
      await Future<void>.delayed(delay);
      drawFrame();
    }
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    // Unmount the tree so its State objects run dispose(), then release the
    // owners we created.
    RenderObjectToWidgetAdapter<RenderBox>(
      container: boundary,
    ).attachToRenderTree(buildOwner, root);
    buildOwner
      ..buildScope(root)
      ..finalizeTree();
    focusManager.dispose();
    pipelineOwner.rootNode = null;
    pipelineOwner.dispose();
    renderView.dispose();
  }
}

/// Whether [style] is the warning style MaterialApp gives text that has no
/// Material ancestor.
bool _isNoMaterialFallback(TextStyle style) =>
    style.decoration == TextDecoration.underline &&
    style.decorationStyle == TextDecorationStyle.double &&
    style.decorationColor == const Color(0xFFFFFF00);

/// Captures what a [RepaintBoundary] already on screen is showing.
Future<Uint8List> renderBoundaryToPng(
  GlobalKey boundaryKey, {
  double? pixelRatio,
}) async {
  final context = boundaryKey.currentContext;
  final renderObject = context?.findRenderObject();
  if (context == null || renderObject is! RenderRepaintBoundary) {
    throw StateError(
      'The key is not attached to a RepaintBoundary that is on screen.',
    );
  }
  final image = await renderObject.toImage(
    pixelRatio: pixelRatio ?? View.of(context).devicePixelRatio,
  );
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Writes [bytes] to a PNG in the system temp directory and returns its path.
Future<String> writeTempPng(Uint8List bytes, {String? fileName}) async {
  final dir = Directory('${Directory.systemTemp.path}/social_story_share');
  await dir.create(recursive: true);
  var name = fileName ?? 'capture_${DateTime.now().microsecondsSinceEpoch}';
  if (!name.toLowerCase().endsWith('.png')) name = '$name.png';
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}
