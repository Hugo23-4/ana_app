import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/assistant/data/services/intent_parser_service.dart';
import 'package:ana_app/features/assistant/domain/entities/user_intent.dart';
import 'package:ana_app/features/assistant/domain/entities/action_proposal.dart';

void main() {
  group('Advanced Intent Parsing & Edge Cases Tests', () {
    late IntentParserService parser;

    setUp(() {
      parser = IntentParserService();
    });

    test('Parses note intent starting with "nota:" or "apunta"', () {
      final input1 = 'Nota: revisar el presupuesto antes del lunes';
      final proposals1 = parser.parse(input1);
      expect(proposals1.isNotEmpty, isTrue);
      expect(proposals1.first.type, UserIntentType.createNote);
      expect(proposals1.first.title.toLowerCase(), contains('presupuesto'));

      final input2 = 'Apunta que la clave del wifi es 1234';
      final proposals2 = parser.parse(input2);
      expect(proposals2.isNotEmpty, isTrue);
      expect(proposals2.first.type, UserIntentType.createNote);
    });

    test('Parses financial income ("Ingreso de 1500 euros")', () {
      final input = 'Ingreso de 1500 euros por proyecto freelance';
      final proposals = parser.parse(input);

      expect(proposals.isNotEmpty, isTrue);
      final prop = proposals.first;
      expect(prop.type, UserIntentType.createFinanceEntry);
      expect(prop.amount, 1500.0);
      expect(prop.category, 'Ingreso');
    });

    test('Parses scheduled event with explicit minutes ("viernes a las 16:30")', () {
      final input = 'El viernes tengo reunión con el equipo a las 16:30';
      final proposals = parser.parse(input);

      expect(proposals.isNotEmpty, isTrue);
      final prop = proposals.first;
      expect(prop.type == UserIntentType.createEvent || prop.type == UserIntentType.createTask, isTrue);
      expect(prop.scheduledDate, isNotNull);
      expect(prop.scheduledDate!.hour, 16);
      expect(prop.scheduledDate!.minute, 30);
    });

    test('Handles empty, null or whitespace input gracefully without crashing', () {
      expect(parser.parse(''), isEmpty);
      expect(parser.parse('   '), isEmpty);
      expect(parser.parse('\n\t  \n'), isEmpty);
    });

    test('Unrecognized general statement defaults to a task proposal safely', () {
      final input = 'Arreglar la persiana de la habitación';
      final proposals = parser.parse(input);

      expect(proposals.length, 1);
      expect(proposals.first.type, UserIntentType.createTask);
      expect(proposals.first.title, contains('persiana'));
      expect(proposals.first.isSelected, isTrue);
    });

    test('ActionProposal properties, icons and labels are complete for all intent types', () {
      final types = [
        UserIntentType.createTask,
        UserIntentType.createShoppingItem,
        UserIntentType.createEvent,
        UserIntentType.createNote,
        UserIntentType.createFinanceEntry,
        UserIntentType.createReminder,
        UserIntentType.organizeWeek,
      ];

      for (final type in types) {
        final prop = ActionProposal(
          id: 'test-${type.name}',
          type: type,
          title: 'Prueba',
          originalSnippet: 'Snippet prueba',
        );

        expect(prop.typeLabel.isNotEmpty, isTrue);
        expect(prop.iconEmoji.isNotEmpty, isTrue);
        expect(prop.isSelected, isTrue);
      }
    });
  });
}
