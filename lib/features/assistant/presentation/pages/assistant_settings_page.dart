import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';

import '../../../../core/services/memory_privacy_service.dart';
import '../../../../core/services/secure_vault_service.dart';
import '../../../../core/services/sync_notifier.dart';
import '../../../../core/localization/locale_notifier.dart';
import '../../../tasks/presentation/notifiers/task_notifier.dart';
import '../../../shopping/presentation/notifiers/shopping_notifier.dart';
import '../../../finances/presentation/notifiers/finances_notifier.dart';
import '../../../calendar/presentation/notifiers/calendar_notifier.dart';
import '../../../notes/presentation/notifiers/notes_notifier.dart';
import '../../../projects/presentation/notifiers/project_notifier.dart';
import '../../../habla/presentation/notifiers/habla_notifier.dart';
import '../../../focus/presentation/notifiers/focus_notifier.dart';

class AssistantSettingsPage extends StatefulWidget {
  const AssistantSettingsPage({super.key});

  @override
  State<AssistantSettingsPage> createState() => _AssistantSettingsPageState();
}

class _AssistantSettingsPageState extends State<AssistantSettingsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;

  bool _isPushToTalk = true;
  double _ttsSpeed = 0.85;
  bool _isConcise = false;
  bool _allowBridge = true;
  bool _hablaEphemeral = false;
  List<String> _memories = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadSettings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await MemoryPrivacyService.loadSettings();
    if (!mounted) return;
    setState(() {
      _isPushToTalk = settings[MemoryPrivacyService.keyPushToTalk] as bool;
      _ttsSpeed = settings[MemoryPrivacyService.keyTtsSpeed] as double;
      _isConcise = settings[MemoryPrivacyService.keyConciseStyle] as bool;
      _allowBridge = settings[MemoryPrivacyService.keyAllowBridge] as bool;
      _hablaEphemeral = settings[MemoryPrivacyService.keyHablaEphemeral] as bool;
      _memories = List<String>.from(settings[MemoryPrivacyService.keyAssistantMemories] as List);
      _isLoading = false;
    });
  }

  Future<void> _handleVaultUnlock() async {
    final vault = SecureVaultService();
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    final isSetup = !vault.hasPinSet;
    String? error;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isSetup ? 'Configurar PIN de Bóveda' : 'Desbloquear Bóveda'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isSetup
                    ? 'Cifra las entradas nuevas o editadas de tu Diario Emocional. '
                        'Si olvidas el PIN no se pueden recuperar (§28).'
                    : 'Introduce tu PIN para leer y guardar tu Diario Emocional (§28).',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pinController,
                autofocus: true,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'PIN (mín. ${SecureVaultService.minPinLength} caracteres)',
                  prefixIcon: const Icon(Icons.pin),
                  errorText: error,
                ),
              ),
              if (isSetup)
                TextField(
                  controller: confirmController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Repite el PIN',
                    prefixIcon: Icon(Icons.pin_outlined),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final pin = pinController.text.trim();
                if (pin.length < SecureVaultService.minPinLength) {
                  setDialogState(() => error = 'PIN demasiado corto');
                  return;
                }
                if (isSetup && pin != confirmController.text.trim()) {
                  setDialogState(() => error = 'Los PIN no coinciden');
                  return;
                }
                final res = await vault.unlock(pin);
                if (ctx.mounted) Navigator.pop(ctx, res);
              },
              child: const Text('Aceptar'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bóveda de Ana desbloqueada 🔓')),
      );
    } else if (ok == false && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN incorrecto. Bóveda bloqueada.')),
      );
    }
  }

  void _handleVaultLock() {
    SecureVaultService().lock();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bóveda cifrada y bloqueada 🔒')),
    );
  }

  Future<void> _addMemoryDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Añadir dato a la memoria'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Ej. Suelo hacer deporte los martes a las 19:00',
            labelText: 'Preferencia o hábito',
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final updated = await MemoryPrivacyService.addAssistantMemory(result);
      setState(() => _memories = updated);
    }
  }

  void _exportDataModal() {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonimo';
    final tasksNotifier = context.read<TaskNotifier>();
    final shoppingNotifier = context.read<ShoppingNotifier>();
    final financesNotifier = context.read<FinancesNotifier>();
    final calendarNotifier = context.read<CalendarNotifier>();
    final notesNotifier = context.read<NotesNotifier>();
    final projectsNotifier = context.read<ProjectNotifier>();
    final hablaNotifier = context.read<HablaNotifier>();
    final focusNotifier = context.read<FocusNotifier>();

    final tasksData = tasksNotifier.tasks
        .map((t) => {'id': t.id, 'title': t.title, 'completed': t.completed, 'createdAt': t.createdAt.toIso8601String()})
        .toList();

    final allShopping = [...shoppingNotifier.pendingItems, ...shoppingNotifier.purchasedItems];
    final shoppingData = allShopping
        .map((s) => {'id': s.id, 'name': s.name, 'price': s.price, 'category': s.category, 'isBought': s.isBought})
        .toList();

    final financesData = financesNotifier.entries
        .map((f) => {'id': f.id, 'type': f.type, 'category': f.category, 'amount': f.amount, 'description': f.description})
        .toList();

    final eventsData = calendarNotifier.events
        .map((e) => {'id': e.id, 'title': e.title, 'date': e.date.toIso8601String()})
        .toList();

    final notesData = notesNotifier.notes
        .map((n) => {'id': n.id, 'content': n.content, 'type': n.type, 'createdAt': n.createdAt.toIso8601String()})
        .toList();

    final projectsData = projectsNotifier.projects
        .map((p) => {'id': p.id, 'title': p.title, 'color': p.colorHex})
        .toList();

    final journalData = hablaNotifier.journalEntries
        .map((j) => {'id': j.id, 'mood': j.mood, 'felt': j.felt, 'date': j.date.toIso8601String()})
        .toList();

    final focusData = {
      'totalMinutes': focusNotifier.stats.totalFocusMinutes,
      'points': focusNotifier.stats.totalPoints,
      'dailyStreak': focusNotifier.stats.currentStreakDays,
    };

    final jsonStr = MemoryPrivacyService.exportUserDataJson(
      userId: uid,
      tasks: tasksData,
      shoppingItems: shoppingData,
      finances: financesData,
      events: eventsData,
      notes: notesData,
      projects: projectsData,
      journalEntries: journalData,
      focusStats: focusData,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '📦 Exportación Soberana de Datos',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Tus datos te pertenecen (§28 del Roadmap). Puedes copiar este JSON para realizar copias de seguridad o migraciones.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    jsonStr,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copiar JSON al portapapeles'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: jsonStr));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Datos copiados al portapapeles ✓'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final hablaNotifier = context.watch<HablaNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes, Memoria y Privacidad'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.tune), text: 'App'),
            Tab(icon: Icon(Icons.psychology), text: 'Memoria'),
            Tab(icon: Icon(Icons.security), text: 'Privacidad'),
            Tab(icon: Icon(Icons.file_download_outlined), text: 'Exportar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: Memoria de la App
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Modo push-to-talk'),
                      subtitle: const Text('Mantén pulsado para hablar con Ana; suelta para enviar'),
                      value: _isPushToTalk,
                      onChanged: (val) {
                        setState(() => _isPushToTalk = val);
                        MemoryPrivacyService.saveBool(MemoryPrivacyService.keyPushToTalk, val);
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Sugerencias cruzadas inteligentes'),
                      subtitle: const Text('Proponer registrar gastos tras compras o planificar día (§15)'),
                      value: _allowBridge,
                      onChanged: (val) {
                        setState(() => _allowBridge = val);
                        MemoryPrivacyService.saveBool(MemoryPrivacyService.keyAllowBridge, val);
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Estilo de respuesta conciso'),
                      subtitle: const Text('Respuestas directas y sintetizadas de Ana'),
                      value: _isConcise,
                      onChanged: (val) {
                        setState(() => _isConcise = val);
                        MemoryPrivacyService.saveBool(MemoryPrivacyService.keyConciseStyle, val);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Velocidad de locución de voz (TTS)'),
                      subtitle: Text('${(_ttsSpeed * 100).toInt()}% de velocidad estándar'),
                      trailing: SizedBox(
                        width: 140,
                        child: Slider(
                          value: _ttsSpeed,
                          min: 0.5,
                          max: 1.2,
                          divisions: 7,
                          onChanged: (val) {
                            setState(() => _ttsSpeed = val);
                            MemoryPrivacyService.saveDouble(MemoryPrivacyService.keyTtsSpeed, val);
                          },
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Consumer<LocaleNotifier>(
                      builder: (context, localeNotifier, _) {
                        return ListTile(
                          leading: const Icon(Icons.language_rounded, color: Colors.indigo),
                          title: const Text('Idioma / Language (§35)'),
                          subtitle: Text(localeNotifier.isSpanish ? 'Español (predeterminado)' : 'English (en)'),
                          trailing: DropdownButton<String>(
                            value: const ['es', 'en'].contains(localeNotifier.languageCode)
                                ? localeNotifier.languageCode
                                : 'es',
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(value: 'es', child: Text('🇪🇸 Español')),
                              DropdownMenuItem(value: 'en', child: Text('🇬🇧 English')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                localeNotifier.setLocale(Locale(val));
                              }
                            },
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    Consumer<SyncNotifier>(
                      builder: (context, syncNotifier, _) {
                        final isOffline = syncNotifier.isOffline;
                        return ListTile(
                          leading: Icon(
                            isOffline ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
                            color: isOffline ? Colors.amber : Colors.teal,
                          ),
                          title: const Text('Sincronización Offline-First (§30)'),
                          subtitle: Text(syncNotifier.status.statusMessage),
                          trailing: TextButton(
                            child: const Text('Comprobar'),
                            onPressed: () => syncNotifier.checkSyncStatus(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.hub_outlined, color: Colors.teal),
                      title: const Text('Integraciones y Conectores (§24)'),
                      subtitle: const Text('Google Calendar, Tiempo, Noticias, Notion'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () => Navigator.pushNamed(context, '/integraciones'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.bolt_rounded, color: Colors.amber),
                      title: const Text('Reglas y Automatizaciones (§25)'),
                      subtitle: const Text('Comportamientos proactivos con confirmación'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () => Navigator.pushNamed(context, '/automatizaciones'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Consumer<AuthNotifier>(
                  builder: (context, authNotifier, _) {
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: authNotifier.isGuestMode ? Colors.amber : Colors.indigo,
                        child: Icon(
                          authNotifier.isGuestMode ? Icons.person_outline : Icons.account_circle,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        authNotifier.isGuestMode ? 'Sesión: Modo Invitado (Demo)' : 'Cuenta: ${authNotifier.userDisplayName}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(authNotifier.user?.email ?? 'Sin vinculación a correo'),
                      trailing: TextButton.icon(
                        icon: const Icon(Icons.logout, size: 18, color: Colors.red),
                        label: const Text('Salir', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Cerrar sesión'),
                              content: const Text('¿Deseas salir y volver a la pantalla de bienvenida?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancelar'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Salir'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true && context.mounted) {
                            Navigator.pop(context);
                            await authNotifier.signOut();
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // TAB 2: Memoria del Asistente
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.indigo.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.indigo),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Transparencia total (§13): aquí puedes ver exactamente qué hábitos y preferencias recuerda Ana sobre ti.',
                        style: TextStyle(fontSize: 12, color: Colors.indigo.shade900),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hechos y preferencias (${_memories.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Añadir'),
                    onPressed: _addMemoryDialog,
                  ),
                ],
              ),
              if (_memories.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text('La memoria del asistente está limpia')),
                )
              else
                ..._memories.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final text = entry.value;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: const Icon(Icons.lightbulb_outline, color: Colors.amber),
                      title: Text(text, style: const TextStyle(fontSize: 13)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                        onPressed: () async {
                          final updated = await MemoryPrivacyService.removeAssistantMemory(idx);
                          setState(() => _memories = updated);
                        },
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                icon: const Icon(Icons.delete_forever),
                label: const Text('Olvidar toda la memoria aprendida'),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('¿Olvidar memoria del asistente?'),
                      content: const Text(
                        'Ana restablecerá a cero los hábitos y preferencias aprendidos.',
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Olvidar'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await MemoryPrivacyService.clearAssistantMemories();
                    setState(() => _memories = []);
                  }
                },
              ),
            ],
          ),

          // TAB 3: Privacidad y H.A.B.L.A.
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: SwitchListTile(
                  secondary: const Icon(Icons.visibility_off, color: Colors.purple),
                  title: const Text('Modo efímero / Sin rastro'),
                  subtitle: const Text('Las sesiones de H.A.B.L.A. no se guardarán en la nube (§13)'),
                  value: _hablaEphemeral || hablaNotifier.ephemeralMode,
                  onChanged: (val) {
                    setState(() => _hablaEphemeral = val);
                    hablaNotifier.setEphemeralMode(val);
                    MemoryPrivacyService.saveBool(MemoryPrivacyService.keyHablaEphemeral, val);
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Bóveda Cifrada y Protección (§28 & §29)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Builder(
                builder: (context) {
                  final vault = SecureVaultService();
                  final isUnlocked = vault.isUnlocked;
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isUnlocked ? Colors.green.shade50 : Colors.indigo.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isUnlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                                  color: isUnlocked ? Colors.green : Colors.indigo,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isUnlocked ? 'Bóveda Desbloqueada 🔓' : 'Bóveda Bloqueada 🔒',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    Text(
                                      isUnlocked
                                          ? 'Diario Emocional legible y cifrado al guardar'
                                          : (vault.hasPinSet
                                              ? 'Diario Emocional cifrado con AES-256'
                                              : 'Configura un PIN para cifrar tu Diario Emocional'),
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (isUnlocked)
                                OutlinedButton.icon(
                                  icon: const Icon(Icons.lock_outline, size: 16),
                                  label: const Text('Bloquear ahora'),
                                  onPressed: _handleVaultLock,
                                )
                              else
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.key, size: 16),
                                  label: Text(vault.hasPinSet ? 'Desbloquear con PIN' : 'Configurar PIN'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.indigo,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: _handleVaultUnlock,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Derecho al olvido y eliminación de datos sensibles',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.chat_bubble_outline, color: Colors.purple),
                      title: const Text('Borrar historial de H.A.B.L.A.'),
                      subtitle: Text('${hablaNotifier.sessions.length} sesiones registradas'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.purple.shade100, foregroundColor: Colors.purple.shade900),
                        child: const Text('Borrar'),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Borrar sesiones de escucha'),
                              content: const Text('Se eliminarán de forma irreversible todas las conversaciones con Ana en H.A.B.L.A.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                                ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await hablaNotifier.clearAllTalkSessions();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sesiones de H.A.B.L.A. eliminadas')));
                            }
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.book_outlined, color: Colors.purple),
                      title: const Text('Borrar Diario Emocional'),
                      subtitle: Text('${hablaNotifier.journalEntries.length} entradas registradas'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.purple.shade100, foregroundColor: Colors.purple.shade900),
                        child: const Text('Borrar'),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Borrar Diario Emocional'),
                              content: const Text('Se eliminarán de forma irreversible todas las reflexiones del Diario.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                                ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await hablaNotifier.clearAllJournalEntries();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entradas del Diario Emocional eliminadas')));
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // TAB 4: Exportación Soberana de Datos
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.cloud_download_outlined, size: 48, color: Colors.blue),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Portabilidad de Datos (§28)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Exporta todas tus tareas, compras, notas, finanzas, eventos y reflexiones en un formato abierto JSON estándar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.file_download),
                  label: const Text('Generar archivo de exportación'),
                  onPressed: _exportDataModal,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
