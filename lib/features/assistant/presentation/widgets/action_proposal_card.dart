import 'package:flutter/material.dart';
import '../../domain/entities/action_proposal.dart';
import '../../domain/entities/user_intent.dart';

class ActionProposalCard extends StatelessWidget {
  final ActionProposal proposal;
  final VoidCallback onToggleSelect;
  final VoidCallback onConfirm;
  final VoidCallback onDismiss;

  const ActionProposalCard({
    super.key,
    required this.proposal,
    required this.onToggleSelect,
    required this.onConfirm,
    required this.onDismiss,
  });

  Color _getTypeColor(UserIntentType type) {
    switch (type) {
      case UserIntentType.createTask:
        return Colors.green.shade600;
      case UserIntentType.createShoppingItem:
        return Colors.orange.shade700;
      case UserIntentType.createEvent:
        return Colors.blue.shade600;
      case UserIntentType.createReminder:
        return Colors.purple.shade600;
      case UserIntentType.createFinanceEntry:
        return Colors.teal.shade600;
      case UserIntentType.createNote:
        return Colors.amber.shade800;
      default:
        return Colors.indigo.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = _getTypeColor(proposal.type);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: proposal.isSelected ? color.withValues(alpha: 0.5) : Colors.grey.withValues(alpha: 0.2),
          width: proposal.isSelected ? 1.5 : 1,
        ),
      ),
      color: isDark
          ? (proposal.isSelected ? color.withValues(alpha: 0.12) : theme.cardColor)
          : (proposal.isSelected ? color.withValues(alpha: 0.05) : Colors.grey.shade50),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: proposal.isSelected,
                  activeColor: color,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  onChanged: (_) => onToggleSelect(),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(proposal.iconEmoji, style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 4),
                      Text(
                        proposal.typeLabel,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  color: Colors.grey.shade600,
                  tooltip: 'Descartar propuesta',
                  onPressed: onDismiss,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 8, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    proposal.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (proposal.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      proposal.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                      ),
                    ),
                  ],
                  if (proposal.amount != null && proposal.amount! > 0) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.teal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Importe: ${proposal.amount!.toStringAsFixed(2)} €',
                        style: const TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                  if (proposal.quantity != null && proposal.quantity! > 1) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Cantidad: ${proposal.quantity}',
                      style: TextStyle(color: Colors.orange.shade800, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onDismiss,
                  child: const Text('Descartar', style: TextStyle(color: Colors.grey)),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Confirmar'),
                  onPressed: onConfirm,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
