import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/core/widgets/empty_state_view.dart';

void main() {
  group('EmptyStateView Widget Tests', () {
    testWidgets('renders icon, title and description correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.checklist_rounded,
              title: 'Todo al día',
              description: 'No tienes tareas pendientes ahora mismo.',
            ),
          ),
        ),
      );

      // Verify widget appearance
      expect(find.text('Todo al día'), findsOneWidget);
      expect(find.text('No tienes tareas pendientes ahora mismo.'), findsOneWidget);
      expect(find.byIcon(Icons.checklist_rounded), findsOneWidget);

      // Button should not be present if actionLabel is null
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('renders action button and responds to tap', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.shopping_bag_outlined,
              title: 'Lista vacía',
              description: 'No hay productos en la lista.',
              actionLabel: 'Añadir artículo',
              actionIcon: Icons.add,
              onActionPressed: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      // Let animation finish
      await tester.pumpAndSettle();

      expect(find.text('Lista vacía'), findsOneWidget);
      expect(find.text('Añadir artículo'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);

      // Tap action button
      await tester.tap(find.text('Añadir artículo'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('applies custom accentColor to icon container', (tester) async {
      const customColor = Colors.teal;

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.note_alt_outlined,
              title: 'Sin notas',
              description: 'Tu bloc de notas está vacío.',
              accentColor: customColor,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final iconFinder = find.byIcon(Icons.note_alt_outlined);
      expect(iconFinder, findsOneWidget);
      final iconWidget = tester.widget<Icon>(iconFinder);
      expect(iconWidget.color, customColor);
    });
  });
}
