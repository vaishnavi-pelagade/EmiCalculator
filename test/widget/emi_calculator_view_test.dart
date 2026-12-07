import 'package:emi_calculator/app/modules/emi/bindings/emi_binding.dart';
import 'package:emi_calculator/app/modules/emi/views/emi_calculator_view.dart';
import 'package:emi_calculator/app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);

    EmiBinding().dependencies();
    // Plain theme in tests: avoids google_fonts network fetches.
    await tester.pumpWidget(
      GetMaterialApp(
        theme: ThemeData(colorSchemeSeed: AppColors.primary),
        home: const EmiCalculatorView(),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (name, size) in [
    ('desktop', const Size(1280, 1000)),
    ('mobile', const Size(390, 1800)),
  ]) {
    testWidgets('renders EMI and validates input ($name)', (tester) async {
      await pumpApp(tester, size);

      expect(find.text('₹10,258'), findsOneWidget);
      expect(find.text('Total interest'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('rateField')), '99');
      await tester.pumpAndSettle();
      expect(find.textContaining('Enter between 0.1%'), findsOneWidget);
      expect(find.text('Check your inputs'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('rateField')), '10');
      await tester.pumpAndSettle();
      expect(find.text('Check your inputs'), findsNothing);
      expect(find.text('₹10,624'), findsOneWidget);
    });
  }

  testWidgets('schedule stays expanded across an invalid input', (
    tester,
  ) async {
    await pumpApp(tester, const Size(1280, 2400));

    await tester.tap(find.text('Year-wise repayment schedule'));
    await tester.pumpAndSettle();
    expect(find.text('BALANCE'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('rateField')), '99');
    await tester.pumpAndSettle();
    expect(find.text('Year-wise repayment schedule'), findsNothing);

    await tester.enterText(find.byKey(const Key('rateField')), '10');
    await tester.pumpAndSettle();
    expect(find.text('BALANCE'), findsOneWidget);
  });
}
