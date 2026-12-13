import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/models/enums.dart';
import 'package:labai_tracker/widgets/status_chip.dart';

void main() {
  testWidgets('StatusChip shows the Hebrew label of each status',
      (tester) async {
    for (final status in ItemStatus.values) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: StatusChip(status: status)),
      ));
      expect(find.text(status.label), findsOneWidget);
    }
  });
}
