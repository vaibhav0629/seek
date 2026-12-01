import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seek/core/widgets/loading_view.dart';

void main() {
  testWidgets('the loading screen shows "seek" and no spinner', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoadingView())),
    );

    expect(find.text('seek'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('an optional label is shown under it', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LoadingView(label: 'Loading clubs')),
      ),
    );

    expect(find.text('seek'), findsOneWidget);
    expect(find.text('Loading clubs'), findsOneWidget);
  });
}