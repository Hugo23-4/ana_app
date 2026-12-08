import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ana_app/features/auth/presentation/notifiers/auth_notifier.dart';

import 'package:ana_app/features/calendar/presentation/notifiers/calendar_notifier.dart';
import 'package:ana_app/features/tasks/presentation/notifiers/task_notifier.dart';
import 'package:ana_app/features/shopping/presentation/notifiers/shopping_notifier.dart';
import 'package:ana_app/features/finances/presentation/notifiers/finances_notifier.dart';
import 'package:ana_app/features/notes/presentation/notifiers/notes_notifier.dart';
import 'package:ana_app/features/reminders/presentation/notifiers/reminders_notifier.dart';
import 'package:ana_app/features/projects/presentation/notifiers/project_notifier.dart';
import 'package:ana_app/features/projects/presentation/pages/project_detail_page.dart';
import 'package:ana_app/features/assistant/presentation/widgets/quick_capture_sheet.dart';

import '../widgets/daily_briefing_card.dart';
import '../widgets/today_agenda_section.dart';
import '../widgets/global_search_delegate.dart';
import '../widgets/location_context_banner.dart';
import 'package:ana_app/core/widgets/sync_indicator_badge.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _showBottomMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                'Acciones Rápidas',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.indigo,
                child: Icon(Icons.mic, color: Colors.white, size: 20),
              ),
              title: const Text('🎙️ Cuéntaselo a Ana (Captura rápida)', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Habla o escribe libremente; Ana lo organiza'),
              onTap: () {
                Navigator.pop(context);
                QuickCaptureSheet.show(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder_special, color: Colors.indigo),
              title: const Text('📁 Ver y gestionar proyectos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/proyectos');
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.event, color: Colors.blue),
              title: const Text('➕ Crear evento en calendario'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/calendario');
              },
            ),
            ListTile(
              leading: const Icon(Icons.task, color: Colors.green),
              title: const Text('➕ Crear nueva tarea'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/tareas');
              },
            ),
            ListTile(
              leading: const Icon(Icons.note_add, color: Colors.amber),
              title: const Text('📝 Añadir nota de texto'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/notas');
              },
            ),
            ListTile(
              leading: const Icon(Icons.brush, color: Colors.deepPurple),
              title: const Text('🎨 Crear nota dibujada'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/nota-dibujada');
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active, color: Colors.redAccent),
              title: const Text('🔔 Programar recordatorio'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/crear-recordatorio');
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_shopping_cart, color: Colors.orange),
              title: const Text('🛒 Añadir ítem a la compra'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/compras');
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet, color: Colors.teal),
              title: const Text('💰 Registrar movimiento financiero'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/crear-o-editar-finanzas');
              },
            ),
            ListTile(
              leading: const Icon(Icons.spa_rounded, color: Colors.teal),
              title: const Text('🌱 H.A.B.L.A. (Acompañamiento y escucha)'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/habla');
              },
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined, color: Colors.deepOrange),
              title: const Text('⏱️ Modo Focus (25 min)'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/focus');
              },
            ),
            ListTile(
              leading: const Icon(Icons.insights_rounded, color: Colors.deepPurple),
              title: const Text('📊 Revisión semanal'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/revision-semanal');
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome, color: Colors.indigo),
              title: const Text('📅 Plan My Day (Smart Scheduling)'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/plan-my-day');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bolt_rounded, color: Colors.amber),
              title: const Text('⚡ Reglas y Automatizaciones'),
              subtitle: const Text('Comportamientos proactivos con confirmación'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/automatizaciones');
              },
            ),
            ListTile(
              leading: const Icon(Icons.hub_outlined, color: Colors.teal),
              title: const Text('🔌 Integraciones y Conectores'),
              subtitle: const Text('Calendarios, previsión del tiempo y noticias'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/integraciones');
              },
            ),
            ListTile(
              leading: const Icon(Icons.book_outlined, color: Colors.indigo),
              title: const Text('📓 Notion Workspace'),
              subtitle: const Text('Mi Espacio, Conectar e Importar'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/notion');
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.tune_rounded, color: Colors.blueGrey),
              title: const Text('⚙️ Ajustes, Memoria y Privacidad'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/ajustes');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required int done,
    required int total,
    required String route,
    Color? color,
  }) {
    final percent = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final themeColor = color ?? Colors.indigo;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: themeColor.withValues(alpha: isDark ? 0.25 : 0.15)),
      ),
      color: isDark ? const Color(0xFF222430) : Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, route),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: isDark ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: themeColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$done de $total completadas',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: percent),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    builder: (context, val, _) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: themeColor.withValues(alpha: isDark ? 0.2 : 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${(val * 100).round()}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            color: themeColor,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: percent),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, _) => LinearProgressIndicator(
                    value: val,
                    color: themeColor,
                    backgroundColor: themeColor.withValues(alpha: isDark ? 0.15 : 0.1),
                    minHeight: 7,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickAccess(BuildContext context, String label, IconData icon, String route, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF222430) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withValues(alpha: isDark ? 0.25 : 0.15),
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: isDark ? 0.08 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: isDark ? 0.25 : 0.15),
                      color.withValues(alpha: isDark ? 0.12 : 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withValues(alpha: 0.25)),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authNotifier = context.watch<AuthNotifier>();
    final userName = authNotifier.userDisplayName;

    final taskNotifier = context.watch<TaskNotifier>();
    final shoppingNotifier = context.watch<ShoppingNotifier>();
    final calendarNotifier = context.watch<CalendarNotifier>();
    final financesNotifier = context.watch<FinancesNotifier>();
    final notesNotifier = context.watch<NotesNotifier>();
    final remindersNotifier = context.watch<RemindersNotifier>();
    final projectNotifier = context.watch<ProjectNotifier>();

    final today = DateTime.now();

    // Eventos y recordatorios de hoy
    final todayEvents = calendarNotifier.events.where((e) => _isSameDay(e.date, today)).toList();
    final todayReminders = remindersNotifier.reminders.where((r) => _isSameDay(r.dateTime, today)).toList();

    // Tareas pendientes
    final pendingTasks = taskNotifier.tasks.where((t) => !t.completed).toList();
    final tasksDone = taskNotifier.tasks.where((t) => t.completed).length;
    final totalTasks = taskNotifier.tasks.length;

    // Compras
    final purchasesDone = shoppingNotifier.purchasedItems.length;
    final purchasesPending = shoppingNotifier.pendingItems.length;
    final totalPurchases = purchasesDone + purchasesPending;

    // Finanzas del mes actual
    double ingresosTotal = 0;
    double gastosTotal = 0;
    for (final e in financesNotifier.entries) {
      if (e.date.year == today.year && e.date.month == today.month) {
        if (e.type == 'ingreso') ingresosTotal += e.amount;
        if (e.type == 'gasto') gastosTotal += e.amount;
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo.shade500, Colors.deepPurple.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Ana',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Tu Asistente Personal',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          const SyncIndicatorBadge(),
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Buscar en todo Ana',
            onPressed: () {
              showSearch(
                context: context,
                delegate: GlobalSearchDelegate(
                  projects: projectNotifier.projects,
                  tasks: taskNotifier.tasks,
                  shoppingItems: [
                    ...shoppingNotifier.pendingItems,
                    ...shoppingNotifier.purchasedItems,
                  ],
                  notes: notesNotifier.notes,
                  events: calendarNotifier.events,
                  financeEntries: financesNotifier.entries,
                  reminders: remindersNotifier.reminders,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.mic_none_rounded),
            tooltip: 'Asistente Ana (Voz)',
            onPressed: () => Navigator.pushNamed(context, '/asistente-voz'),
          ),
          PopupMenuButton<String>(
            tooltip: 'Menú principal y cuenta',
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.indigo.withValues(alpha: isDark ? 0.25 : 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.more_vert_rounded, size: 20),
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onSelected: (value) async {
              switch (value) {
                case 'habla':
                  Navigator.pushNamed(context, '/habla');
                  break;
                case 'revision':
                  Navigator.pushNamed(context, '/revision-semanal');
                  break;
                case 'plan':
                  Navigator.pushNamed(context, '/plan-my-day');
                  break;
                case 'agente':
                  Navigator.pushNamed(context, '/modo-agente');
                  break;
                case 'notion':
                  Navigator.pushNamed(context, '/notion');
                  break;
                case 'ajustes':
                  Navigator.pushNamed(context, '/ajustes');
                  break;
                case 'logout':
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Cerrar sesión'),
                      content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancelar'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Cerrar sesión'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    await context.read<AuthNotifier>().signOut();
                  }
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      authNotifier.userEmail ?? (authNotifier.isGuest ? 'Modo sin conexión' : 'Cuenta activa'),
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    ),
                    const Divider(),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'habla',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.spa_rounded, color: Colors.teal),
                  title: Text('H.A.B.L.A. • Espacio de escucha'),
                ),
              ),
              const PopupMenuItem(
                value: 'revision',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.insights_rounded, color: Colors.deepPurple),
                  title: Text('Revisión semanal'),
                ),
              ),
              const PopupMenuItem(
                value: 'plan',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.calendar_month_rounded, color: Colors.indigo),
                  title: Text('Planificar día con IA'),
                ),
              ),
              const PopupMenuItem(
                value: 'agente',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.psychology_rounded, color: Colors.deepPurple),
                  title: Text('Modo Agente • Tu Semana'),
                ),
              ),
              const PopupMenuItem(
                value: 'notion',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.book_outlined, color: Colors.indigo),
                  title: Text('Notion Workspace'),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'ajustes',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.tune_rounded, color: Colors.blueGrey),
                  title: Text('Ajustes y Privacidad'),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout_rounded, color: Colors.redAccent),
                  title: Text('Cerrar sesión', style: TextStyle(color: Colors.redAccent)),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBottomMenu(context),
        tooltip: 'Menú de acciones',
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // 1. Saludo y fecha
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Hola, $userName! 👋',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    DateFormat("EEEE, d 'de' MMMM", 'es_ES').format(today),
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              if (pendingTasks.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: isDark ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt, size: 14, color: Colors.indigo),
                      const SizedBox(width: 4),
                      Text(
                        '${pendingTasks.length} activas',
                        style: TextStyle(
                          color: isDark ? Colors.indigo.shade200 : Colors.indigo,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // 2. Daily Briefing Card ("Buenos días / Resumen de hoy")
          DailyBriefingCard(
            todayEvents: todayEvents,
            pendingTasks: pendingTasks,
            todayReminders: todayReminders,
            pendingPurchases: purchasesPending,
            onToggleTask: (task) {
              taskNotifier.toggleCompleted(task);
            },
          ),

          const SizedBox(height: 14),

          // Contexto de Ubicación & Geofencing (§6 & §22)
          const LocationContextBanner(),

          const SizedBox(height: 14),

          // 3. Hero Quick Capture
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => QuickCaptureSheet.show(context),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(Icons.mic, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Cuéntaselo a Ana',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'IA',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Tú hablas, Ana organiza tareas, compras y eventos.',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 14),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 4. Agenda inmediata de hoy (Eventos + Recordatorios)
          TodayAgendaSection(
            events: todayEvents,
            reminders: todayReminders,
          ),

          const SizedBox(height: 24),

          // 5. Progreso y métricas generales
          Text(
            '📈 Progreso y actividad',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          _buildProgressCard(
            context: context,
            title: 'Tareas pendientes y completadas',
            icon: Icons.check_circle_outline_rounded,
            done: tasksDone,
            total: totalTasks,
            route: '/tareas',
            color: Colors.indigo,
          ),
          _buildProgressCard(
            context: context,
            title: 'Lista de compras',
            icon: Icons.shopping_bag_outlined,
            done: purchasesDone,
            total: totalPurchases,
            route: '/compras',
            color: Colors.orange,
          ),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Colors.teal.withValues(alpha: isDark ? 0.25 : 0.15),
              ),
            ),
            color: isDark ? const Color(0xFF222430) : Colors.white,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.pushNamed(context, '/finanzas'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.teal.withValues(alpha: isDark ? 0.2 : 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.teal, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Balance mensual',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '+${ingresosTotal.toStringAsFixed(2)} €  •  -${gastosTotal.toStringAsFixed(2)} €',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: (ingresosTotal - gastosTotal) >= 0
                            ? Colors.teal.withValues(alpha: 0.12)
                            : Colors.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            (ingresosTotal - gastosTotal) >= 0
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            size: 13,
                            color: (ingresosTotal - gastosTotal) >= 0 ? Colors.teal : Colors.red,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${(ingresosTotal - gastosTotal).toStringAsFixed(2)} €',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: (ingresosTotal - gastosTotal) >= 0 ? Colors.teal : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (projectNotifier.projects.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '📁 Proyectos activos (${projectNotifier.projects.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/proyectos'),
                  child: const Text('Ver todos', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: projectNotifier.projects.map((p) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ActionChip(
                      avatar: Text(p.iconEmoji),
                      label: Text(p.title),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProjectDetailPage(project: p),
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 24),

          // 6. Accesos a los módulos
          Text(
            '⚡ Módulos',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Proyectos', Icons.folder_rounded, '/proyectos', Colors.indigo)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Calendario', Icons.calendar_today_rounded, '/calendario', Colors.blue)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Tareas', Icons.checklist_rounded, '/tareas', Colors.green)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Notas', Icons.notes_rounded, '/notas', Colors.amber.shade800)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Compras', Icons.shopping_bag_rounded, '/compras', Colors.orange)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Finanzas', Icons.account_balance_wallet_rounded, '/finanzas', Colors.teal)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Recordatorios', Icons.notifications_rounded, '/ver-recordatorios', Colors.purple)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'H.A.B.L.A.', Icons.spa_rounded, '/habla', Colors.teal.shade700)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Diario', Icons.book_outlined, '/habla-diario', Colors.purple.shade700)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Focus', Icons.timer_outlined, '/focus', Colors.deepOrange)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Revisión', Icons.insights_rounded, '/revision-semanal', Colors.deepPurple)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Plan Day', Icons.auto_awesome, '/plan-my-day', Colors.indigo.shade700)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Agente', Icons.psychology_rounded, '/modo-agente', Colors.deepPurple.shade700)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Reglas', Icons.bolt_rounded, '/automatizaciones', Colors.amber.shade900)),
                  SizedBox(width: itemWidth, child: _quickAccess(context, 'Conectores', Icons.hub_outlined, '/integraciones', Colors.teal.shade800)),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
