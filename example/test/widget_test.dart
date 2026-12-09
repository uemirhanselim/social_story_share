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
          return 'success';
        });
  });

  testWidgets('shows every share action', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Stories'), findsOneWidget);
    expect(find.text('Instagram Story · background'), findsOneWidget);
    expect(find.text('Installed: none of the supported apps'), findsOneWidget);
  });

  testWidgets('reports the result of a share', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();

    expect(find.text('WhatsApp: success'), findsOneWidget);
  });
}
