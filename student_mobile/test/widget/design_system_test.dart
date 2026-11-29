import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_mobile/shared/models/availability.dart';
import 'package:student_mobile/shared/models/order_status.dart';
import 'package:student_mobile/shared/widgets/availability_badge.dart';
import 'package:student_mobile/shared/widgets/empty_state.dart';
import 'package:student_mobile/shared/widgets/order_status_timeline.dart';
import 'package:student_mobile/shared/widgets/primary_button.dart';

void main() {
  testWidgets('PrimaryButton disables itself while loading', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PrimaryButton(label: 'Place Order', isLoading: true),
        ),
      ),
    );

    final Finder button = find.byType(ElevatedButton);
    expect(button, findsOneWidget);
    expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is Semantics && widget.properties.label == 'Place Order, loading',
      ),
      findsOneWidget,
    );
  });

  testWidgets('EmptyState shows an actionable retry', (WidgetTester tester) async {
    bool pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            title: 'No orders yet',
            message: 'Your orders will appear here.',
            actionLabel: 'Browse menu',
            onAction: () => pressed = true,
          ),
        ),
      ),
    );

    expect(find.text('No orders yet'), findsOneWidget);
    await tester.tap(find.text('Browse menu'));
    expect(pressed, isTrue);
  });

  testWidgets('AvailabilityBadge renders a text label, not colour alone',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AvailabilityBadge(Availability.lowStock)),
      ),
    );

    expect(find.text('Low stock'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is Semantics && widget.properties.label == 'Availability: Low stock',
      ),
      findsOneWidget,
    );
  });

  testWidgets('OrderStatusTimeline highlights the current stage',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: OrderStatusTimeline(status: OrderStatus.preparing)),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is Semantics && widget.properties.label == 'Preparing, current',
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is Semantics && widget.properties.label == 'Ready for Pickup, pending',
      ),
      findsOneWidget,
    );
  });
}
