import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapok_app/core/widgets/validated_text_field.dart';

void main() {
  testWidgets('a submitted field drops its error once it is valid', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: form,
            child: ValidatedTextField(
              controller: controller,
              label: 'Name',
              validator: (v) => (v ?? '').isEmpty ? 'Required' : null,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Required'), findsNothing);

    expect(form.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Ana');
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '');
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
  });
}
