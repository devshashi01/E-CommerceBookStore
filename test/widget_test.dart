import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/main.dart';

void main() {
  testWidgets('BookWorm app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BookWormApp());
    expect(find.text('Book Worm'), findsOneWidget);
  });
}
