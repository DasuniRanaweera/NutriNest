
import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/main.dart';

void main() {
  testWidgets('NutriNest app starts successfully',
          (WidgetTester tester) async {
        // Start the application
            await tester.pumpWidget(const NutriNestApp());

            expect(find.byType(NutriNestApp), findsOneWidget);

        // Allow the 3-second splash timer to complete
        await tester.pump(const Duration(seconds: 3));

        // Finish any remaining screen animations
        await tester.pumpAndSettle();
      });
}
