import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_game/app.dart';

void main() {
  testWidgets('boots with controls and toggles play state', (tester) async {
    await tester.pumpWidget(const LifeGameApp());
    await tester.pump();

    expect(find.text('GEN'), findsOneWidget);
    expect(find.text('POP'), findsOneWidget);
    expect(find.text('运行'), findsOneWidget);
    expect(find.text('画笔'), findsOneWidget);

    await tester.tap(find.text('运行'));
    await tester.pump();
    expect(find.text('暂停'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
