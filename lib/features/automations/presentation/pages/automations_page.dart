import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/automation_rule.dart';
import '../notifiers/automation_notifier.dart';

class AutomationsPage extends StatelessWidget {
  const AutomationsPage({super.key});

  IconData _getIconForTrigger(AutomationTriggerType type) {
    switch (type) {
      case AutomationTriggerType.scheduledTime:
        return Icons.schedule_rounded;
      case AutomationTriggerType.eventBefore:
        return Icons.event_available_rounded;
      case AutomationTriggerType.focusAccumulated:
        return Icons.timer_outlined;
      case AutomationTriggerType.shoppingBought:
        return Icons.shopping_bag_outlined;
      case AutomationTriggerType.taskStagnant:
        return Icons.pending_actions_rounded;
    }
  }

  Color _getColorForTrigger(AutomationTriggerType type) {
    switch (type) {
      case AutomationTriggerType.scheduledTime:
        return Colors.indigo;
      case AutomationTriggerType.eventBefore:
        return Colors.blue;
      case AutomationTriggerType.focusAccumulated:
        return Colors.deepOrange;
      case AutomationTriggerType.shoppingBought:
        return Colors.teal;
      case AutomationTriggerType.taskStagnant:
        return Colors.amber.shade800;
    }
  }

  void _showLogsModal(BuildContext context, AutomationNotifier notifier) {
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
                Row(
                  children: const [
                    Icon(Icons.history_rounded, color: Colors.indigo),
                    SizedBox(width: 8),
                    Text(
                      'Registro de Ejecuciones (Log)',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Transparencia total (§25): historial de eventos disparados y decisiones tomadas.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const Divider(height: 20),
            Expanded(
              child: notifier.logs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.fact_check_outlined, size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          const Text('No hay registros de ejecución recientes'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: notifier.logs.length,
                      itemBuilder: (context, index) {
                        final log = notifier.logs[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: Icon(
                              log.wasAcceptedByUser ? Icons.check_circle : Icons.cancel,
                              color: log.wasAcceptedByUser ? Colors.green : Colors.grey,
                            ),
                            title: Text(log.ruleTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: Text(
                              '${log.message}\n${DateFormat('dd/MM/yyyy HH:mm', 'es_ES').format(log.timestamp)}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (notifier.logs.isNotEmpty)
              OutlinedButton.icon(
                icon: const Icon(Icons.delete_sweep, size: 18),
                label: const Text('Limpiar historial de log'),
                onPressed: () {
                  notifier.clearLogs();
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showAddCustomRuleDialog(BuildContext context, AutomationNotifier notifier) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final conditionController = TextEditingController(text: 'Diariamente a las 18:00');
    AutomationTriggerType selectedTrigger = AutomationTriggerType.scheduledTime;
    AutomationActionType selectedAction = AutomationActionType.dailyBriefing;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nueva regla de automatización'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título de la regla',
                    hintText: 'Ej. Recordatorio de entrenamiento',
                  ),
                ),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción / Acción',
                    hintText: 'Ej. Proponer preparar bolsa de deporte',
                  ),
                ),
                TextField(
                  controller: conditionController,
                  decoration: const InputDecoration(
                    labelText: 'Condición del disparador',
                    hintText: 'Ej. Todos los días a las 18:00',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<AutomationTriggerType>(
                  initialValue: selectedTrigger,
                  decoration: const InputDecoration(labelText: 'Tipo de disparador'),
                  items: AutomationTriggerType.values.map((t) {
                    return DropdownMenuItem(value: t, child: Text(t.name));
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedTrigger = v);
                  },
                ),
                DropdownButtonFormField<AutomationActionType>(
                  initialValue: selectedAction,
                  decoration: const InputDecoration(labelText: 'Acción propuesta'),
                  items: AutomationActionType.values.map((a) {
                    return DropdownMenuItem(value: a, child: Text(a.name));
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedAction = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text.trim();
                if (title.isEmpty) return;

                notifier.saveRule(
                  AutomationRule(
                    id: '',
                    title: title,
                    description: descController.text.trim(),
                    triggerType: selectedTrigger,
                    actionType: selectedAction,
                    isEnabled: true,
                    requiresConfirmation: true,
                    triggerCondition: conditionController.text.trim(),
                    createdAt: DateTime.now(),
                  ),
                );
                Navigator.pop(ctx);
              },
              child: const Text('Crear regla'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<AutomationNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reglas y Automatizaciones'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Registro de ejecuciones (Log)',
            onPressed: () => _showLogsModal(context, notifier),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nueva regla'),
        onPressed: () => _showAddCustomRuleDialog(context, notifier),
      ),
      body: notifier.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Banner de transparencia y control del usuario (§25)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.indigo.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock_clock_outlined, color: Colors.indigo),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Control Total y Soberanía (§25)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.indigo),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Toda automatización es visible y revocable. Ana te propone acciones antes de ejecutarlas.',
                              style: TextStyle(fontSize: 12, color: Colors.indigo.shade900),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Lista de propuestas activas si las hay
                if (notifier.activeProposals.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: Colors.amber, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Propuestas inteligentes activas (${notifier.activeProposals.length})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...notifier.activeProposals.map((prop) {
                    return Card(
                      color: Colors.amber.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: Colors.amber.shade300),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.lightbulb, color: Colors.amber, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    prop.rule.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(prop.proposalMessage, style: const TextStyle(fontSize: 12)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  child: const Text('Descartar', style: TextStyle(color: Colors.grey)),
                                  onPressed: () => notifier.handleProposalDecision(prop, wasAccepted: false),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade800, foregroundColor: Colors.white),
                                  child: const Text('Aceptar y ver'),
                                  onPressed: () {
                                    notifier.handleProposalDecision(prop, wasAccepted: true);
                                    Navigator.pushNamed(context, prop.actionRoute);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                ],

                // Lista de reglas configuradas
                Row(
                  children: [
                    const Icon(Icons.rule_folder_outlined, color: Colors.indigo, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Reglas configuradas (${notifier.rules.length})',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                ...notifier.rules.map((rule) {
                  final triggerIcon = _getIconForTrigger(rule.triggerType);
                  final triggerColor = _getColorForTrigger(rule.triggerType);

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey.withValues(alpha: 0.15)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: triggerColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(triggerIcon, color: triggerColor, size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rule.title,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      rule.description,
                                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: rule.isEnabled,
                                activeThumbColor: triggerColor,
                                onChanged: (val) => notifier.toggleRule(rule.id, val),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Chip(
                                avatar: const Icon(Icons.bolt, size: 14, color: Colors.indigo),
                                label: Text(rule.triggerCondition, style: const TextStyle(fontSize: 11)),
                                backgroundColor: Colors.indigo.withValues(alpha: 0.06),
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              if (rule.requiresConfirmation)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Pide permiso',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
    );
  }
}
