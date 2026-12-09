import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:social_story_share_example/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('social_story_share'), (
          call,
        ) async {
          if (call.method == 'isInstalled') return false;
          if (call.method == 'shareToSystem') {
            return {'result': 'success', 'app': 'com.whatsapp'};
          }
          return 'success';
        });
  });

  testWidgets('shows every share action', (tester) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();

    expect(find.text('Stories'), findsOneWidget);
    expect(find.text('Instagram Story'), findsOneWidget);
    expect(find.text('Reels'), findsOneWidget);
    expect(find.text('Instagram Reels'), findsOneWidget);
    expect(find.text('Facebook Reels'), findsOneWidget);
    expect(find.text('Installed: none of the supported apps'), findsOneWidget);
  });

  testWidgets('reports the result of a share', (tester) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();

    expect(find.text('WhatsApp: success'), findsOneWidget);
  });

  testWidgets('shows which app the share sheet went to', (tester) async {
    await _pumpTall(tester);
    await tester.pumpAndSettle();

    final button = find.text('Share sheet · tells you the app');
    // Rendering the story card is real async work, so let it run.
    await tester.runAsync(() async {
      await tester.tap(button);
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pumpAndSettle();

    expect(
      find.text('Share sheet · tells you the app: success → com.whatsapp'),
      findsOneWidget,
    );
  });
}

/// The demo is a long list; a tall screen keeps every button built.
Future<void> _pumpTall(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(800, 4000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MyApp());
}
