import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/secure_vault_service.dart';
import '../notifiers/habla_notifier.dart';
import '../../domain/entities/journal_entry.dart';

class HablaJournalPage extends StatelessWidget {
  const HablaJournalPage({super.key});

  void _showAddEditEntryDialog(BuildContext context, {JournalEntry? entryToEdit}) {
    final notifier = context.read<HablaNotifier>();
    final isEditing = entryToEdit != null;

    final feltController = TextEditingController(text: entryToEdit?.felt ?? '');
    final affectedController = TextEditingController(text: entryToEdit?.affected ?? '');
    final understoodController = TextEditingController(text: entryToEdit?.understood ?? '');
    final nextStepsController = TextEditingController(text: entryToEdit?.nextSteps ?? '');
    String selectedMood = entryToEdit?.mood ?? '🙂';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);

          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.edit_note, color: Colors.purple),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isEditing ? 'Editar Entrada de Diario' : 'Nueva Entrada de Diario',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Estado de ánimo:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['😄', '🙂', '😐', '😕', '😞', '😣'].map((emoji) {
                      final isSel = selectedMood == emoji;
                      return ChoiceChip(
                        label: Text(emoji, style: const TextStyle(fontSize: 18)),
                        selected: isSel,
                        onSelected: (_) => setModalState(() => selectedMood = emoji),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    label: '¿Cómo me he sentido?',
                    controller: feltController,
                    hint: 'Describe tus emociones...',
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    label: '¿Qué me ha afectado?',
                    controller: affectedController,
                    hint: 'Situación o causas...',
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    label: '¿Qué he entendido o aclarado?',
                    controller: understoodController,
                    hint: 'Perspectiva o aprendizaje...',
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    label: '¿Qué voy a hacer ahora?',
                    controller: nextStepsController,
                    hint: 'Paso pequeño o descanso...',
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => navigator.pop(),
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check),
                        label: Text(isEditing ? 'Actualizar' : 'Guardar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          final entry = JournalEntry(
                            id: entryToEdit?.id ?? '',
                            userId: (entryToEdit?.userId != null && entryToEdit!.userId.isNotEmpty)
                                ? entryToEdit.userId
                                : notifier.currentUserId,
                            date: entryToEdit?.date ?? DateTime.now(),
                            mood: selectedMood,
                            felt: feltController.text.trim(),
                            affected: affectedController.text.trim(),
                            understood: understoodController.text.trim(),
                            nextSteps: nextStepsController.text.trim(),
                            sessionId: entryToEdit?.sessionId,
                          );

                          try {
                            await notifier.saveJournalEntry(entry);
                          } on VaultLockedException catch (e) {
                            messenger.showSnackBar(SnackBar(content: Text(e.toString())));
                            return;
                          }
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(isEditing ? 'Entrada actualizada.' : 'Entrada guardada en tu Diario.'),
                              backgroundColor: Colors.purple,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.purple),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: 2,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<HablaNotifier>();
    final entries = notifier.journalEntries;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.book_outlined, color: Colors.purple, size: 22),
            SizedBox(width: 8),
            Text('Diario Emocional', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: entries.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book_outlined, size: 64, color: Colors.purple.shade200),
                  const SizedBox(height: 16),
                  const Text(
                    'Tu diario emocional está vacío.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Text(
                      'Cuando converses en H.A.B.L.A., podrás resumir y guardar tus reflexiones aquí.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Crear Primera Entrada'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade600,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _showAddEditEntryDialog(context),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final dateStr = '${entry.date.day}/${entry.date.month}/${entry.date.year} ${entry.date.hour.toString().padLeft(2, '0')}:${entry.date.minute.toString().padLeft(2, '0')}';

                return Card(
                  elevation: 1,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(entry.mood, style: const TextStyle(fontSize: 26)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dateStr,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                  Text(
                                    'Registro reflexivo',
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              color: Colors.grey.shade600,
                              tooltip: entry.isLocked ? 'Desbloquea la Bóveda para editar' : 'Editar entrada',
                              onPressed: entry.isLocked
                                  ? null
                                  : () => _showAddEditEntryDialog(context, entryToEdit: entry),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18),
                              color: Colors.red.shade400,
                              tooltip: 'Borrar entrada',
                              onPressed: () => notifier.deleteJournalEntry(entry.id),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        if (entry.felt.isNotEmpty) ...[
                          _buildDetailRow('Sentimiento:', entry.felt, Icons.favorite_border),
                          const SizedBox(height: 8),
                        ],
                        if (entry.affected.isNotEmpty) ...[
                          _buildDetailRow('Situación / Causa:', entry.affected, Icons.cloud_outlined),
                          const SizedBox(height: 8),
                        ],
                        if (entry.understood.isNotEmpty) ...[
                          _buildDetailRow('Claridad / Aprendizaje:', entry.understood, Icons.lightbulb_outline),
                          const SizedBox(height: 8),
                        ],
                        if (entry.nextSteps.isNotEmpty) ...[
                          _buildDetailRow('Próximo paso:', entry.nextSteps, Icons.arrow_forward_rounded),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: entries.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: Colors.purple.shade600,
              foregroundColor: Colors.white,
              onPressed: () => _showAddEditEntryDialog(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildDetailRow(String label, String text, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.purple.shade400),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              children: [
                TextSpan(
                  text: '$label ',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                ),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
