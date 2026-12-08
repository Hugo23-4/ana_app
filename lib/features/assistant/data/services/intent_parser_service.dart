import '../../domain/entities/action_proposal.dart';
import '../../domain/entities/user_intent.dart';

class IntentParserService {
  /// Procesa una frase en lenguaje natural y genera una o varias propuestas de acción estructuradas.
  List<ActionProposal> parse(String input) {
    final cleanInput = input.trim();
    if (cleanInput.isEmpty) return [];

    // 1. Detección de comandos globales de briefing o planificación
    final lower = cleanInput.toLowerCase();
    if (_isDailyBriefing(lower)) {
      return [
        ActionProposal(
          id: _generateId(),
          type: UserIntentType.dailyBriefing,
          title: 'Resumen Diario ("Buenos días")',
          description: 'Consultar eventos, tareas y prioridades para hoy.',
          originalSnippet: cleanInput,
        ),
      ];
    }

    if (_isPlanDay(lower)) {
      return [
        ActionProposal(
          id: _generateId(),
          type: UserIntentType.planDay,
          title: 'Planificar mi día',
          description: 'Generar una propuesta de horario y orden para tus actividades.',
          originalSnippet: cleanInput,
        ),
      ];
    }

    if (_isOrganizeWeek(lower)) {
      return [
        ActionProposal(
          id: _generateId(),
          type: UserIntentType.organizeWeek,
          title: 'Organizar mi semana',
          description: 'Revisión y optimización de tareas, eventos y objetivos de los próximos 7 días.',
          originalSnippet: cleanInput,
        ),
      ];
    }

    if (_isSearch(lower)) {
      final query = _extractSearchQuery(cleanInput);
      return [
        ActionProposal(
          id: _generateId(),
          type: UserIntentType.search,
          title: 'Buscar: "$query"',
          description: 'Buscar en tareas, notas, eventos y compras.',
          originalSnippet: cleanInput,
        ),
      ];
    }

    // 2. Desglose en múltiples sub-oraciones si contiene conectores
    final segments = _splitCompoundSentence(cleanInput);
    final proposals = <ActionProposal>[];

    for (final segment in segments) {
      final trimmedSegment = segment.trim();
      if (trimmedSegment.isEmpty) continue;
      final proposal = _parseSegment(trimmedSegment);
      if (proposal != null) {
        proposals.add(proposal);
      }
    }

    // Si no se detectó nada específico, crear una tarea por defecto
    if (proposals.isEmpty) {
      proposals.add(
        ActionProposal(
          id: _generateId(),
          type: UserIntentType.createTask,
          title: cleanInput,
          originalSnippet: cleanInput,
        ),
      );
    }

    return proposals;
  }

  /// Divide frases con conectores como " y ", " además ", " luego ", " también "
  List<String> _splitCompoundSentence(String text) {
    // Si la frase contiene ' y ' pero no es un número compuesto ni frase fija
    final regex = RegExp(r'\s+(?:y|e|además|luego|también|\.|\;)\s+', caseSensitive: false);
    final splits = text.split(regex);
    if (splits.length > 1) {
      return splits;
    }
    return [text];
  }

  ActionProposal? _parseSegment(String segment) {
    final lower = segment.toLowerCase().trim();
    if (lower.isEmpty) return null;

    final dateInfo = _extractDateTime(lower);
    final scheduledDate = dateInfo.dateTime;
    var cleanedText = dateInfo.cleanedText;

    // A. FINANZAS: Gasto / Ingreso
    final financeMatch = _tryParseFinance(lower, segment, scheduledDate);
    if (financeMatch != null) return financeMatch;

    // B. RECORDATORIO:
    if (_isReminder(lower)) {
      var title = cleanedText
          .replaceAll(
            RegExp(
              r'^(?:recuérdame|recordarme|recuerda|avísame|avisame|llámame|llamame|despiértame|despiertame|ponme un recordatorio|recordatorio)\s*(?:de|para|que)?\s*',
              caseSensitive: false,
            ),
            '',
          )
          .trim();
      if (title.isEmpty) title = segment;
      return ActionProposal(
        id: _generateId(),
        type: UserIntentType.createReminder,
        title: _capitalize(title),
        description: scheduledDate != null ? 'Programado para ${_formatDateTime(scheduledDate)}' : '',
        scheduledDate: scheduledDate ?? DateTime.now().add(const Duration(hours: 1)),
        originalSnippet: segment,
      );
    }

    // C. COMPRAS:
    if (_isShopping(lower)) {
      var itemName = cleanedText
          .replaceAll(RegExp(r'^(?:comprar|compra|añadir a la compra|apuntar a la compra|añade a la compra|lista de compra)\s*(?:un|una|unos|unas|de)?\s*', caseSensitive: false), '')
          .trim();
      if (itemName.isEmpty) itemName = segment;
      final quantity = _extractQuantity(itemName);
      return ActionProposal(
        id: _generateId(),
        type: UserIntentType.createShoppingItem,
        title: _capitalize(itemName),
        quantity: quantity,
        category: _guessShoppingCategory(itemName),
        originalSnippet: segment,
      );
    }

    // D. NOTA:
    if (_isNote(lower)) {
      var content = cleanedText
          .replaceAll(RegExp(r'^(?:nota\s*:|crear nota|apunta esto|apunta que|apunta|guarda esta nota|escribe una nota)\s*', caseSensitive: false), '')
          .trim();
      if (content.isEmpty) content = segment;
      return ActionProposal(
        id: _generateId(),
        type: UserIntentType.createNote,
        title: _capitalize(content),
        originalSnippet: segment,
      );
    }

    // E. EVENTO EN CALENDARIO:
    if (_isEvent(lower, scheduledDate)) {
      var title = cleanedText
          .replaceAll(RegExp(r'^(?:reunión|cita|evento|clase|tengo que ir a|ir a)\s*', caseSensitive: false), '')
          .trim();
      if (title.isEmpty) title = segment;
      return ActionProposal(
        id: _generateId(),
        type: UserIntentType.createEvent,
        title: _capitalize(title),
        description: scheduledDate != null ? 'Agendado: ${_formatDateTime(scheduledDate)}' : '',
        scheduledDate: scheduledDate ?? DateTime.now(),
        originalSnippet: segment,
      );
    }

    // F. TAREA POR DEFECTO:
    var taskTitle = cleanedText
        .replaceAll(RegExp(r'^(?:tengo que|debo|hay que|hacer|tarea)\s*', caseSensitive: false), '')
        .trim();
    if (taskTitle.isEmpty) taskTitle = segment;

    return ActionProposal(
      id: _generateId(),
      type: UserIntentType.createTask,
      title: _capitalize(taskTitle),
      description: scheduledDate != null ? 'Fecha límite sugerida: ${_formatDateTime(scheduledDate)}' : '',
      scheduledDate: scheduledDate,
      originalSnippet: segment,
    );
  }

  // --- Detección de intenciones auxiliares ---

  bool _isDailyBriefing(String text) {
    return text.contains('buenos días') ||
        text.contains('buenos dias') ||
        text.contains('qué tengo hoy') ||
        text.contains('que tengo hoy') ||
        text.contains('resumen de hoy') ||
        text.contains('dime mi día') ||
        text.contains('agenda de hoy');
  }

  bool _isPlanDay(String text) {
    return text.contains('planifica mi día') ||
        text.contains('planifica mi dia') ||
        text.contains('organiza mi día') ||
        text.contains('organiza mi dia') ||
        text.contains('planifica mi tarde') ||
        text.contains('planifica la tarde');
  }

  bool _isOrganizeWeek(String text) {
    return text.contains('organiza mi semana') ||
        text.contains('organizar la semana') ||
        text.contains('planifica mi semana') ||
        text.contains('planificar la semana') ||
        text.contains('resumen semanal') ||
        text.contains('revisión semanal') ||
        text.contains('revision semanal');
  }

  bool _isSearch(String text) {
    return text.startsWith('buscar') ||
        text.startsWith('busca') ||
        text.startsWith('dónde está') ||
        text.startsWith('donde esta') ||
        text.startsWith('encuentra');
  }

  String _extractSearchQuery(String text) {
    return text
        .replaceAll(RegExp(r'^(?:buscar|busca|dónde está|donde esta|encuentra)\s*', caseSensitive: false), '')
        .trim();
  }

  bool _isReminder(String text) {
    return text.contains('recuérdame') ||
        text.contains('recuerdame') ||
        text.contains('recordar') ||
        text.contains('recordatorio') ||
        text.contains('avísame') ||
        text.contains('avisame') ||
        text.contains('llámame') ||
        text.contains('llamame') ||
        text.contains('despiértame') ||
        text.contains('despiertame') ||
        text.contains('alarma') ||
        text.contains('alerta');
  }

  bool _isShopping(String text) {
    return text.startsWith('comprar') ||
        text.startsWith('compra') ||
        text.contains('a la compra') ||
        text.contains('en la compra') ||
        text.contains('lista de compra');
  }

  bool _isNote(String text) {
    return text.startsWith('nota') ||
        text.startsWith('apunta') ||
        text.contains('crear nota') ||
        text.contains('apunta esto') ||
        text.contains('guarda esta nota') ||
        text.contains('escribe esto');
  }

  bool _isEvent(String text, DateTime? date) {
    final eventKeywords = ['reunión', 'reunion', 'cita', 'evento', 'clase', 'conferencia', 'médico', 'dentista', 'partido', 'taller'];
    for (final kw in eventKeywords) {
      if (text.contains(kw)) return true;
    }
    // Si tiene una fecha explícita y palabras de desplazamiento o encuentro
    if (date != null && (text.contains('ir a') || text.contains('quedada') || text.contains('cena') || text.contains('comida'))) {
      return true;
    }
    return false;
  }

  ActionProposal? _tryParseFinance(String lower, String original, DateTime? scheduledDate) {
    final amountRegex = RegExp(r'(\d+(?:[.,]\d{1,2})?)\s*(?:€|euros|euro)');
    final match = amountRegex.firstMatch(lower);

    final isGasto = lower.contains('gasto') ||
        lower.contains('gasté') ||
        lower.contains('gaste') ||
        lower.contains('pagué') ||
        lower.contains('pague') ||
        lower.contains('he pagado') ||
        lower.contains('costó') ||
        lower.contains('costo') ||
        lower.contains('pagar');

    final isIngreso = lower.contains('ingreso') ||
        lower.contains('ingresé') ||
        lower.contains('cobré') ||
        lower.contains('cobre') ||
        lower.contains('nómina') ||
        lower.contains('nomina') ||
        lower.contains('me pagaron');

    if (match != null || isGasto || isIngreso) {
      double amount = 0.0;
      if (match != null) {
        final rawAmount = match.group(1)!.replaceAll(',', '.');
        amount = double.tryParse(rawAmount) ?? 0.0;
      }

      final type = isIngreso ? 'ingreso' : 'gasto';
      var title = original
          .replaceAll(amountRegex, '')
          .replaceAll(RegExp(r'\b(?:gasto de|gasté|gaste|pagué|pague|he pagado|ingreso de|cobré|cobre|nómina de)\b', caseSensitive: false), '')
          .trim();

      if (title.isEmpty) title = isIngreso ? 'Ingreso registrado' : 'Gasto registrado';

      return ActionProposal(
        id: _generateId(),
        type: UserIntentType.createFinanceEntry,
        title: _capitalize(title),
        description: type == 'ingreso' ? 'Ingreso monetario' : 'Gasto monetario',
        amount: amount,
        category: _guessFinanceCategory(lower),
        scheduledDate: scheduledDate ?? DateTime.now(),
        originalSnippet: original,
      );
    }

    return null;
  }

  // --- Extracción de fechas y horas en español ---

  _DateTimeExtractionResult _extractDateTime(String text) {
    final now = DateTime.now();
    DateTime? extractedDate;
    var cleaned = text;

    // Hora (ej. "a las 8", "a las 18:30", "a las 9:00", "a las 10 de la mañana")
    int? hour;
    int? minute;
    final timeRegex = RegExp(r'a\s+las\s+(\d{1,2})(?::(\d{2}))?\s*(de\s+la\s+tarde|de\s+la\s+mañana|de\s+la\s+noche)?', caseSensitive: false);
    final timeMatch = timeRegex.firstMatch(text);
    if (timeMatch != null) {
      hour = int.tryParse(timeMatch.group(1)!);
      minute = timeMatch.group(2) != null ? int.tryParse(timeMatch.group(2)!) : 0;
      final modifier = timeMatch.group(3)?.toLowerCase();
      if (modifier != null && (modifier.contains('tarde') || modifier.contains('noche')) && hour != null && hour < 12) {
        hour += 12;
      }
      cleaned = cleaned.replaceAll(timeMatch.group(0)!, '').trim();
    }

    // Fechas relativas
    if (cleaned.contains('pasado mañana')) {
      extractedDate = now.add(const Duration(days: 2));
      cleaned = cleaned.replaceAll('pasado mañana', '').trim();
    } else if (cleaned.contains('mañana')) {
      extractedDate = now.add(const Duration(days: 1));
      cleaned = cleaned.replaceAll('mañana', '').trim();
    } else if (cleaned.contains('hoy')) {
      extractedDate = now;
      cleaned = cleaned.replaceAll('hoy', '').trim();
    } else {
      // Días de la semana ("el lunes", "el jueves", etc.)
      final daysMap = {
        'lunes': DateTime.monday,
        'martes': DateTime.tuesday,
        'miércoles': DateTime.wednesday,
        'miercoles': DateTime.wednesday,
        'jueves': DateTime.thursday,
        'viernes': DateTime.friday,
        'sábado': DateTime.saturday,
        'sabado': DateTime.saturday,
        'domingo': DateTime.sunday,
      };

      for (final entry in daysMap.entries) {
        final pattern = RegExp(r'\b(?:el\s+|este\s+)?' + entry.key + r'\b', caseSensitive: false);
        if (pattern.hasMatch(cleaned)) {
          extractedDate = _nextDateForWeekday(now, entry.value);
          cleaned = cleaned.replaceAll(pattern, '').trim();
          break;
        }
      }
    }

    if (extractedDate != null) {
      final h = hour ?? 9;
      final m = minute ?? 0;
      extractedDate = DateTime(extractedDate.year, extractedDate.month, extractedDate.day, h, m);
    } else if (hour != null) {
      extractedDate = DateTime(now.year, now.month, now.day, hour, minute ?? 0);
      if (extractedDate.isBefore(now)) {
        extractedDate = extractedDate.add(const Duration(days: 1));
      }
    }

    return _DateTimeExtractionResult(dateTime: extractedDate, cleanedText: cleaned);
  }

  DateTime _nextDateForWeekday(DateTime from, int targetWeekday) {
    int daysToAdd = targetWeekday - from.weekday;
    if (daysToAdd <= 0) {
      daysToAdd += 7;
    }
    return from.add(Duration(days: daysToAdd));
  }

  int _extractQuantity(String text) {
    final qtyMatch = RegExp(r'^\s*(\d+)\s+').firstMatch(text);
    if (qtyMatch != null) {
      return int.tryParse(qtyMatch.group(1)!) ?? 1;
    }
    return 1;
  }

  String _guessShoppingCategory(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('leche') || lower.contains('queso') || lower.contains('yogur') || lower.contains('mantequilla')) {
      return 'Lácteos';
    }
    if (lower.contains('manzana') || lower.contains('plátano') || lower.contains('lechuga') || lower.contains('tomate') || lower.contains('fruta')) {
      return 'Frutas y Verduras';
    }
    if (lower.contains('carne') || lower.contains('pollo') || lower.contains('pescado') || lower.contains('ternera')) {
      return 'Carnicería';
    }
    if (lower.contains('batería') || lower.contains('pila') || lower.contains('cable') || lower.contains('cargador')) {
      return 'Electrónica';
    }
    return 'Supermercado';
  }

  String _guessFinanceCategory(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('cena') || lower.contains('comida') || lower.contains('restaurante') || lower.contains('bar') || lower.contains('café')) {
      return 'Restauración';
    }
    if (lower.contains('gasolina') || lower.contains('metro') || lower.contains('taxi') || lower.contains('uber') || lower.contains('bus')) {
      return 'Transporte';
    }
    if (lower.contains('compra') || lower.contains('supermercado') || lower.contains('mercadona')) {
      return 'Alimentación';
    }
    if (lower.contains('nómina') || lower.contains('nomina') || lower.contains('sueldo') || lower.contains('salario')) {
      return 'Nómina';
    }
    if (lower.contains('ingreso') || lower.contains('ingresé') || lower.contains('ingrese')) {
      return 'Ingreso';
    }
    return 'Varios';
  }

  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month a las $hour:$minute';
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  String _generateId() {
    return 'prop_${DateTime.now().millisecondsSinceEpoch}_${(100 + (DateTime.now().microsecond % 900))}';
  }
}

class _DateTimeExtractionResult {
  final DateTime? dateTime;
  final String cleanedText;

  _DateTimeExtractionResult({required this.dateTime, required this.cleanedText});
}
