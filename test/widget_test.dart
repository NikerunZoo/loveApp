import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:love_app/main.dart';

void main() {
  testWidgets('App 鍚姩姝ｅ父', (WidgetTester tester) async {
    await tester.pumpWidget(const LoveApp());
    // 楠岃瘉鍚姩椤垫覆鏌撴垚鍔?    expect(find.text('灞炰簬鎴戜滑'), findsOneWidget);
    expect(find.text('馃挄'), findsOneWidget);
  });
}
