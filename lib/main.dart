import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';

import 'core/services/notification_service.dart';
import 'core/services/sync_service.dart';
import 'core/services/sync_notifier.dart';
import 'core/services/secure_vault_service.dart';
import 'core/services/voice_recognition_service.dart';
import 'core/localization/locale_notifier.dart';

// Shopping
import 'features/shopping/data/repositories/shopping_repository_impl.dart';
import 'features/shopping/domain/usecases/get_shopping_items_usecase.dart';
import 'features/shopping/domain/usecases/get_purchased_items_usecase.dart';
import 'features/shopping/domain/usecases/add_shopping_item_usecase.dart';
import 'features/shopping/domain/usecases/update_shopping_item_usecase.dart';
import 'features/shopping/domain/usecases/delete_shopping_item_usecase.dart';
import 'features/shopping/domain/usecases/toggle_shopping_item_bought_usecase.dart';
import 'features/shopping/domain/usecases/toggle_shopping_item_recurring_usecase.dart';
import 'features/shopping/presentation/notifiers/shopping_notifier.dart';
import 'features/shopping/presentation/pages/shopping_page.dart';
import 'features/shopping/presentation/pages/purchase_history_page.dart';
import 'features/shopping/presentation/pages/purchase_stats_page.dart';

// Tasks
import 'features/tasks/data/repositories/task_repository_impl.dart';
import 'features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'features/tasks/domain/usecases/add_task_usecase.dart';
import 'features/tasks/domain/usecases/update_task_usecase.dart';
import 'features/tasks/domain/usecases/delete_task_usecase.dart';
import 'features/tasks/domain/usecases/toggle_task_completed_usecase.dart';
import 'features/tasks/presentation/notifiers/task_notifier.dart';
import 'features/tasks/presentation/pages/tasks_page.dart';

// Notes
import 'features/notes/data/repositories/note_repository_impl.dart';
import 'features/notes/domain/usecases/get_notes_usecase.dart';
import 'features/notes/domain/usecases/add_text_note_usecase.dart';
import 'features/notes/domain/usecases/add_draw_note_usecase.dart';
import 'features/notes/domain/usecases/delete_note_usecase.dart';
import 'features/notes/presentation/notifiers/notes_notifier.dart';
import 'features/notes/presentation/pages/notes_page.dart';
import 'features/notes/presentation/pages/draw_note_page.dart';

// Calendar
import 'features/calendar/data/repositories/event_repository_impl.dart';
import 'features/calendar/domain/usecases/get_events_usecase.dart';
import 'features/calendar/domain/usecases/add_event_usecase.dart';
import 'features/calendar/domain/usecases/update_event_usecase.dart';
import 'features/calendar/domain/usecases/delete_event_usecase.dart';
import 'features/calendar/presentation/notifiers/calendar_notifier.dart';
import 'features/calendar/presentation/pages/calendar_page.dart';
import 'features/calendar/presentation/pages/calendar_year_page.dart';

// Finances
import 'features/finances/data/repositories/finance_repository_impl.dart';
import 'features/finances/domain/usecases/get_finance_entries_usecase.dart';
import 'features/finances/domain/usecases/add_finance_entry_usecase.dart';
import 'features/finances/domain/usecases/update_finance_entry_usecase.dart';
import 'features/finances/domain/usecases/delete_finance_entry_usecase.dart';
import 'features/finances/presentation/notifiers/finances_notifier.dart';
import 'features/finances/presentation/pages/finances_page.dart';
import 'features/finances/presentation/pages/create_or_edit_finance_entry_page.dart';
import 'features/finances/presentation/pages/finance_stats_page.dart';

// Reminders
import 'features/reminders/data/repositories/reminder_repository_impl.dart';
import 'features/reminders/domain/usecases/get_reminders_usecase.dart';
import 'features/reminders/domain/usecases/add_reminder_usecase.dart';
import 'features/reminders/domain/usecases/update_reminder_usecase.dart';
import 'features/reminders/domain/usecases/delete_reminder_usecase.dart';
import 'features/reminders/presentation/notifiers/reminders_notifier.dart';
import 'features/reminders/presentation/pages/create_reminder_page.dart';
import 'features/reminders/presentation/pages/reminder_list_page.dart';

// Assistant
import 'features/assistant/data/repositories/assistant_repository_impl.dart';
import 'features/assistant/domain/usecases/parse_assistant_input_usecase.dart';
import 'features/assistant/domain/usecases/execute_action_proposal_usecase.dart';
import 'features/assistant/presentation/notifiers/assistant_notifier.dart';
import 'features/assistant/presentation/pages/assistant_page.dart';
import 'features/assistant/presentation/pages/assistant_settings_page.dart';

// Projects
import 'features/projects/data/repositories/project_repository_impl.dart';
import 'features/projects/domain/usecases/get_projects_usecase.dart';
import 'features/projects/domain/usecases/add_project_usecase.dart';
import 'features/projects/domain/usecases/update_project_usecase.dart';
import 'features/projects/domain/usecases/delete_project_usecase.dart';
import 'features/projects/domain/usecases/link_item_to_project_usecase.dart';
import 'features/projects/presentation/notifiers/project_notifier.dart';
import 'features/projects/presentation/pages/projects_page.dart';

// H.A.B.L.A.
import 'features/habla/data/repositories/habla_repository_impl.dart';
import 'features/habla/domain/usecases/get_talk_sessions_usecase.dart';
import 'features/habla/domain/usecases/save_talk_session_usecase.dart';
import 'features/habla/domain/usecases/delete_talk_session_usecase.dart';
import 'features/habla/domain/usecases/get_journal_entries_usecase.dart';
import 'features/habla/domain/usecases/save_journal_entry_usecase.dart';
import 'features/habla/domain/usecases/delete_journal_entry_usecase.dart';
import 'features/habla/presentation/notifiers/habla_notifier.dart';
import 'features/habla/presentation/pages/habla_page.dart';
import 'features/habla/presentation/pages/habla_journal_page.dart';

// Focus
import 'features/focus/data/repositories/focus_repository_impl.dart';
import 'features/focus/domain/usecases/get_focus_sessions_usecase.dart';
import 'features/focus/domain/usecases/save_focus_session_usecase.dart';
import 'features/focus/domain/usecases/get_focus_stats_usecase.dart';
import 'features/focus/presentation/notifiers/focus_notifier.dart';
import 'features/focus/presentation/pages/focus_page.dart';

// Weekly Review
import 'features/weekly_review/presentation/pages/weekly_review_page.dart';

// Plan My Day
import 'features/plan_my_day/presentation/pages/plan_my_day_page.dart';

// Automations
import 'features/automations/data/repositories/automation_repository_impl.dart';
import 'features/automations/presentation/notifiers/automation_notifier.dart';
import 'features/automations/presentation/pages/automations_page.dart';

// Integrations
import 'features/integrations/data/repositories/integrations_repository_impl.dart';
import 'features/integrations/presentation/notifiers/integrations_notifier.dart';
import 'features/integrations/presentation/pages/integrations_page.dart';

// Notion Workspace (§24)
import 'features/notion_workspace/data/repositories/notion_workspace_repository_impl.dart';
import 'features/notion_workspace/presentation/notifiers/notion_workspace_notifier.dart';
import 'features/notion_workspace/presentation/pages/notion_hub_page.dart';

// Agent Mode
import 'features/agent/domain/usecases/orchestrate_week_usecase.dart';
import 'features/agent/domain/usecases/execute_agent_plan_usecase.dart';
import 'features/agent/presentation/notifiers/agent_notifier.dart';
import 'features/agent/presentation/pages/agent_orchestrator_page.dart';

// Auth & Home
import 'features/auth/presentation/notifiers/auth_notifier.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'features/home/presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Configuración Offline-First de Firestore (§30)
  SyncService().configurePersistence();

  await SecureVaultService().load();

  await initializeDateFormatting('es_ES', null);
  await initializeDateFormatting('en_US', null);

  // Inicializar notificaciones locales
  try {
    await NotificationService.init();
  } catch (e) {
    debugPrint('Error al inicializar notificaciones: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Instanciar repositorios
    final shoppingRepo = ShoppingRepositoryImpl();
    final taskRepo = TaskRepositoryImpl();
    final noteRepo = NoteRepositoryImpl();
    final eventRepo = EventRepositoryImpl();
    final financeRepo = FinanceRepositoryImpl();
    final reminderRepo = ReminderRepositoryImpl();
    final projectRepo = ProjectRepositoryImpl();
    final hablaRepo = HablaRepositoryImpl();
    final focusRepo = FocusRepositoryImpl();
    final automationRepo = AutomationRepositoryImpl();
    final integrationsRepo = IntegrationsRepositoryImpl();
    final notionWorkspaceRepo = NotionWorkspaceRepositoryImpl();
    final assistantRepo = AssistantRepositoryImpl(
      taskRepository: taskRepo,
      shoppingRepository: shoppingRepo,
      noteRepository: noteRepo,
      eventRepository: eventRepo,
      reminderRepository: reminderRepo,
      financeRepository: financeRepo,
    );

    return MultiProvider(
      providers: [
        Provider<VoiceRecognitionService>(
          create: (_) => VoiceRecognitionService(),
          dispose: (_, service) => service.cancelListening(),
        ),
        ChangeNotifierProvider(
          create: (_) => SyncNotifier(),
        ),
        ChangeNotifierProvider(
          create: (_) => LocaleNotifier(),
        ),
        ChangeNotifierProvider(
          create: (_) => IntegrationsNotifier(
            repository: integrationsRepo,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NotionWorkspaceNotifier(
            repository: notionWorkspaceRepo,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AutomationNotifier(
            repository: automationRepo,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FocusNotifier(
            getFocusSessionsUseCase: GetFocusSessionsUseCase(focusRepo),
            saveFocusSessionUseCase: SaveFocusSessionUseCase(focusRepo),
            getFocusStatsUseCase: GetFocusStatsUseCase(focusRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => HablaNotifier(
            getTalkSessionsUseCase: GetTalkSessionsUseCase(hablaRepo),
            saveTalkSessionUseCase: SaveTalkSessionUseCase(hablaRepo),
            deleteTalkSessionUseCase: DeleteTalkSessionUseCase(hablaRepo),
            getJournalEntriesUseCase: GetJournalEntriesUseCase(hablaRepo),
            saveJournalEntryUseCase: SaveJournalEntryUseCase(hablaRepo),
            deleteJournalEntryUseCase: DeleteJournalEntryUseCase(hablaRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ProjectNotifier(
            getProjectsUseCase: GetProjectsUseCase(projectRepo),
            addProjectUseCase: AddProjectUseCase(projectRepo),
            updateProjectUseCase: UpdateProjectUseCase(projectRepo),
            deleteProjectUseCase: DeleteProjectUseCase(projectRepo),
            linkItemToProjectUseCase: LinkItemToProjectUseCase(projectRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AssistantNotifier(
            parseAssistantInputUseCase: ParseAssistantInputUseCase(assistantRepo),
            executeActionProposalUseCase: ExecuteActionProposalUseCase(assistantRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ShoppingNotifier(
            getShoppingItemsUseCase: GetShoppingItemsUseCase(shoppingRepo),
            getPurchasedItemsUseCase: GetPurchasedItemsUseCase(shoppingRepo),
            addShoppingItemUseCase: AddShoppingItemUseCase(shoppingRepo),
            updateShoppingItemUseCase: UpdateShoppingItemUseCase(shoppingRepo),
            deleteShoppingItemUseCase: DeleteShoppingItemUseCase(shoppingRepo),
            toggleShoppingItemBoughtUseCase: ToggleShoppingItemBoughtUseCase(shoppingRepo),
            toggleShoppingItemRecurringUseCase: ToggleShoppingItemRecurringUseCase(shoppingRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskNotifier(
            getTasksUseCase: GetTasksUseCase(taskRepo),
            addTaskUseCase: AddTaskUseCase(taskRepo),
            updateTaskUseCase: UpdateTaskUseCase(taskRepo),
            deleteTaskUseCase: DeleteTaskUseCase(taskRepo),
            toggleTaskCompletedUseCase: ToggleTaskCompletedUseCase(taskRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NotesNotifier(
            getNotesUseCase: GetNotesUseCase(noteRepo),
            addTextNoteUseCase: AddTextNoteUseCase(noteRepo),
            addDrawNoteUseCase: AddDrawNoteUseCase(noteRepo),
            deleteNoteUseCase: DeleteNoteUseCase(noteRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CalendarNotifier(
            getEventsUseCase: GetEventsUseCase(eventRepo),
            addEventUseCase: AddEventUseCase(eventRepo),
            updateEventUseCase: UpdateEventUseCase(eventRepo),
            deleteEventUseCase: DeleteEventUseCase(eventRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FinancesNotifier(
            getFinanceEntriesUseCase: GetFinanceEntriesUseCase(financeRepo),
            addFinanceEntryUseCase: AddFinanceEntryUseCase(financeRepo),
            updateFinanceEntryUseCase: UpdateFinanceEntryUseCase(financeRepo),
            deleteFinanceEntryUseCase: DeleteFinanceEntryUseCase(financeRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RemindersNotifier(
            getRemindersUseCase: GetRemindersUseCase(reminderRepo),
            addReminderUseCase: AddReminderUseCase(reminderRepo),
            updateReminderUseCase: UpdateReminderUseCase(reminderRepo),
            deleteReminderUseCase: DeleteReminderUseCase(reminderRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(),
        ),
        ChangeNotifierProvider(
          create: (_) => AgentNotifier(
            orchestrateWeekUseCase: OrchestrateWeekUseCase(),
            executeAgentPlanUseCase: ExecuteAgentPlanUseCase(),
          ),
        ),
      ],
      child: Consumer<LocaleNotifier>(
        builder: (context, localeNotifier, _) => MaterialApp(
        title: 'Ana App',
        locale: localeNotifier.locale,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF10121A),
          cardTheme: CardThemeData(
            color: const Color(0xFF191C28),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: Color(0xFF10121A),
          ),
        ),
        themeMode: ThemeMode.system,
        home: Consumer<AuthNotifier>(
          builder: (context, authNotifier, _) {
            if (authNotifier.isLoading && !authNotifier.isAuthenticated) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (authNotifier.isAuthenticated) {
              return const HomePage();
            }
            return const AuthPage();
          },
        ),
        routes: {
          '/home': (context) => const HomePage(),
          '/auth': (context) => const AuthPage(),
          '/calendario': (context) => const CalendarPage(),
          '/vista-anual': (context) => const CalendarYearPage(),
          '/tareas': (context) => const TasksPage(),
          '/notas': (context) => const NotesPage(),
          '/nota-dibujada': (context) => const DrawNotePage(),
          '/compras': (context) => const ShoppingPage(),
          '/historial-compras': (context) => const PurchaseHistoryPage(),
          '/estadisticas-compras': (context) => const PurchaseStatsPage(),
          '/finanzas': (context) => const FinancesPage(),
          '/crear-o-editar-finanzas': (context) => const CreateOrEditFinanceEntryPage(),
          '/estadisticas-financieras': (context) => const FinanceStatsPage(),
          '/crear-recordatorio': (context) => const CreateReminderPage(),
          '/ver-recordatorios': (context) => const ReminderListPage(),
          '/asistente-voz': (context) => const AssistantPage(),
          '/ajustes-asistente': (context) => const AssistantSettingsPage(),
          '/ajustes': (context) => const AssistantSettingsPage(),
          '/privacidad': (context) => const AssistantSettingsPage(),
          '/proyectos': (context) => const ProjectsPage(),
          '/habla': (context) => const HablaPage(),
          '/habla-diario': (context) => const HablaJournalPage(),
          '/focus': (context) => const FocusPage(),
          '/revision-semanal': (context) => const WeeklyReviewPage(),
          '/plan-my-day': (context) => const PlanMyDayPage(),
          '/automatizaciones': (context) => const AutomationsPage(),
          '/integraciones': (context) => const IntegrationsPage(),
          '/notion': (context) => const NotionHubPage(),
          '/modo-agente': (context) => const AgentOrchestratorPage(),
        },
      ),
      ),
    );
  }
}
