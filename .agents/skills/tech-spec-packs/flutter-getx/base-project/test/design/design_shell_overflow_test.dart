import 'dart:ui';

import 'package:flutter_getx_base/design/design_home_screen.dart';
import 'package:flutter_getx_base/design/main.dart';
import 'package:flutter_test/flutter_test.dart';

/// Design sandbox smoke: the shell renders with no overflow or thrown error.
void main() {
  testWidgets('design shell renders without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const DesignApp());
    await tester.pumpAndSettle();

    expect(find.byType(DesignHomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
