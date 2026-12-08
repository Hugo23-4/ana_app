import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/action_proposal.dart';
import '../../domain/entities/user_intent.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../services/intent_parser_service.dart';

import 'package:ana_app/features/tasks/domain/repositories/task_repository.dart';
import 'package:ana_app/features/shopping/domain/repositories/shopping_repository.dart';
import 'package:ana_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:ana_app/features/notes/domain/repositories/note_repository.dart';
import 'package:ana_app/features/calendar/domain/repositories/event_repository.dart';
import 'package:ana_app/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:ana_app/features/finances/domain/repositories/finance_repository.dart';
import 'package:ana_app/features/finances/domain/entities/finance_entry.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  final IntentParserService _parserService;
  final TaskRepository _taskRepository;
  final ShoppingRepository _shoppingRepository;
  final NoteRepository _noteRepository;
  final EventRepository _eventRepository;
  final ReminderRepository _reminderRepository;
  final FinanceRepository _financeRepository;

  AssistantRepositoryImpl({
    IntentParserService? parserService,
    required TaskRepository taskRepository,
    required ShoppingRepository shoppingRepository,
    required NoteRepository noteRepository,
    required EventRepository eventRepository,
    required ReminderRepository reminderRepository,
    required FinanceRepository financeRepository,
  })  : _parserService = parserService ?? IntentParserService(),
        _taskRepository = taskRepository,
        _shoppingRepository = shoppingRepository,
        _noteRepository = noteRepository,
        _eventRepository = eventRepository,
        _reminderRepository = reminderRepository,
        _financeRepository = financeRepository;

  @override
  Future<List<ActionProposal>> parseInput(String input) async {
    return _parserService.parse(input);
  }

  @override
  Future<bool> executeProposal(ActionProposal proposal) async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    switch (proposal.type) {
      case UserIntentType.createTask:
        await _taskRepository.addTask(
          proposal.title,
          proposal.description,
        );
        return true;

      case UserIntentType.createShoppingItem:
        await _shoppingRepository.addItem(
          ShoppingItem(
            id: '',
            name: proposal.title,
            quantity: proposal.quantity ?? 1,
            category: proposal.category ?? 'Supermercado',
            note: proposal.description,
            isBought: false,
            isRecurring: false,
            createdAt: DateTime.now(),
          ),
        );
        return true;

      case UserIntentType.createNote:
        final content = proposal.description.isNotEmpty
            ? '${proposal.title}\n${proposal.description}'
            : proposal.title;
        await _noteRepository.addTextNote(content);
        return true;

      case UserIntentType.createEvent:
        await _eventRepository.addEvent(
          proposal.title,
          proposal.description,
          proposal.scheduledDate ?? DateTime.now(),
        );
        return true;

      case UserIntentType.createReminder:
        await _reminderRepository.addReminder(
          proposal.title,
          proposal.description,
          proposal.scheduledDate ?? DateTime.now().add(const Duration(hours: 1)),
        );
        return true;

      case UserIntentType.createFinanceEntry:
        await _financeRepository.addEntry(
          FinanceEntry(
            id: '',
            userId: currentUserId,
            type: (proposal.amount != null && proposal.amount! < 0) ? 'gasto' : 'gasto',
            category: proposal.category ?? 'Varios',
            amount: proposal.amount ?? 0.0,
            description: proposal.title,
            date: proposal.scheduledDate ?? DateTime.now(),
            createdAt: DateTime.now(),
          ),
        );
        return true;

      case UserIntentType.search:
      case UserIntentType.summarize:
      case UserIntentType.planDay:
      case UserIntentType.dailyBriefing:
      case UserIntentType.organizeWeek:
      case UserIntentType.unknown:
        // Estas intenciones informativas son manipuladas en la capa de presentación / navegación
        return true;
    }
  }
}
