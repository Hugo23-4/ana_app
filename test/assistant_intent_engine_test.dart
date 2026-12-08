import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/assistant/data/services/intent_parser_service.dart';
import 'package:ana_app/features/assistant/domain/entities/user_intent.dart';
import 'package:ana_app/features/assistant/domain/entities/action_proposal.dart';

void main() {
  group('IntentParserService Tests (Spanish NLP & Intent Engine)', () {
    late IntentParserService parser;

    setUp(() {
      parser = IntentParserService();
    });

    test('Parses compound input into multiple proposals (Task/Event + Shopping)', () {
      final input = 'El jueves tengo que llevar la cámara al taller y comprar una batería';
      final proposals = parser.parse(input);

      expect(proposals.length, 2);
      expect(proposals[0].type == UserIntentType.createEvent || proposals[0].type == UserIntentType.createTask, isTrue);
      expect(proposals[0].title.toLowerCase(), contains('cámara'));
      expect(proposals[0].scheduledDate, isNotNull);

      expect(proposals[1].type, UserIntentType.createShoppingItem);
      expect(proposals[1].title.toLowerCase(), contains('batería'));
    });

    test('Parses reminder with relative date and time', () {
      final input = 'Recuérdame llamar al médico mañana a las 8';
      final proposals = parser.parse(input);

      expect(proposals.length, 1);
      final prop = proposals.first;
      expect(prop.type, UserIntentType.createReminder);
      expect(prop.title.toLowerCase(), contains('médico'));
      expect(prop.scheduledDate, isNotNull);
      expect(prop.scheduledDate!.hour, 8);
    });

    test('Parses finance expense with amount and category guessing', () {
      final input = 'Gasto de 45€ en cena con amigos';
      final proposals = parser.parse(input);

      expect(proposals.length, 1);
      final prop = proposals.first;
      expect(prop.type, UserIntentType.createFinanceEntry);
      expect(prop.amount, 45.0);
      expect(prop.category, 'Restauración');
    });

    test('Parses shopping item with quantity and category', () {
      final input = 'Comprar 2 litros de leche';
      final proposals = parser.parse(input);

      expect(proposals.length, 1);
      final prop = proposals.first;
      expect(prop.type, UserIntentType.createShoppingItem);
      expect(prop.quantity, 2);
      expect(prop.category, 'Lácteos');
    });

    test('Parses daily briefing intent', () {
      final input = 'Buenos días, ¿qué tengo hoy?';
      final proposals = parser.parse(input);

      expect(proposals.length, 1);
      expect(proposals.first.type, UserIntentType.dailyBriefing);
    });

    test('Parses search intent', () {
      final input = 'Buscar tarjeta SD';
      final proposals = parser.parse(input);

      expect(proposals.length, 1);
      expect(proposals.first.type, UserIntentType.search);
      expect(proposals.first.title, contains('tarjeta SD'));
    });

    test('Parses organizeWeek intent for agent mode planning', () {
      final input = 'Ana, organiza mi semana';
      final proposals = parser.parse(input);

      expect(proposals.length, 1);
      expect(proposals.first.type, UserIntentType.organizeWeek);
      expect(proposals.first.typeLabel, 'Organizar Semana');
      expect(proposals.first.iconEmoji, '🗓️');
    });

    test('Parses ambiguous reminder phrasing from Roadmap §31 ("mañana a las 8 llámame para llamar al dentista")', () {
      final input = 'mañana a las 8 llámame para llamar al dentista';
      final proposals = parser.parse(input);

      expect(proposals.length, 1);
      final prop = proposals.first;
      expect(prop.type, UserIntentType.createReminder);
      expect(prop.title.toLowerCase(), 'llamar al dentista');
      expect(prop.scheduledDate, isNotNull);
      expect(prop.scheduledDate!.hour, 8);
      expect(prop.scheduledDate!.minute, 0);
    });

    test('Parses reminder with 24h context ("avísame mañana a las 8 de la tarde para recoger paquete")', () {
      final input = 'avísame mañana a las 8 de la tarde para recoger paquete';
      final proposals = parser.parse(input);

      expect(proposals.length, 1);
      final prop = proposals.first;
      expect(prop.type, UserIntentType.createReminder);
      expect(prop.title.toLowerCase(), contains('recoger paquete'));
      expect(prop.scheduledDate, isNotNull);
      expect(prop.scheduledDate!.hour, 20); // 8 de la tarde = 20:00
      expect(prop.scheduledDate!.minute, 0);
    });

    test('Parses compound input with shopping and call task', () {
      final input = 'comprar fruta y llamar a mamá';
      final proposals = parser.parse(input);

      expect(proposals.length, 2);
      expect(proposals[0].type, UserIntentType.createShoppingItem);
      expect(proposals[0].title.toLowerCase(), contains('fruta'));
      expect(proposals[1].type, UserIntentType.createTask);
      expect(proposals[1].title.toLowerCase(), contains('llamar a mamá'));
    });

    test('ActionProposal copyWith and selection toggling work as expected', () {
      const original = ActionProposal(
        id: '123',
        type: UserIntentType.createTask,
        title: 'Estudiar Flutter',
        originalSnippet: 'Estudiar Flutter',
        isSelected: true,
      );

      final toggled = original.copyWith(isSelected: false);
      expect(toggled.isSelected, isFalse);
      expect(toggled.title, 'Estudiar Flutter');
      expect(toggled.typeLabel, 'Tarea');
      expect(toggled.iconEmoji, '📋');
    });
  });
}
