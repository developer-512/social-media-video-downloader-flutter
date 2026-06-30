import 'package:flutter_test/flutter_test.dart';
import 'package:tiktok_downloader/main.dart';

void main() {
  testWidgets('App launches with title', (WidgetTester tester) async {
    await tester.pumpWidget(const TikTokDownloaderApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Downloader'), findsWidgets);
    expect(find.text('Analyze Link'), findsOneWidget);
  });
}
