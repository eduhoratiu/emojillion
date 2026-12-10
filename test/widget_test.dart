import 'package:flutter_test/flutter_test.dart';

import 'package:emojillion/app.dart';

void main() {
  testWidgets('app starts', (tester) async {
    await tester.pumpWidget(const EmojillionApp());

    expect(find.text('Emojillion'), findsOneWidget);
  });
}
