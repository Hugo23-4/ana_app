import 'package:flutter/material.dart';

class HablaModeChips extends StatelessWidget {
  final String activeMode;
  final ValueChanged<String> onModeSelected;

  const HablaModeChips({
    super.key,
    required this.activeMode,
    required this.onModeSelected,
  });

  static const List<Map<String, String>> modes = [
    {
      'id': 'desahogo',
      'label': 'Desahogo',
      'icon': '🌊',
      'desc': 'Solo escuchar y soltar sin juicios',
    },
    {
      'id': 'ordenar',
      'label': 'Ordenar',
      'icon': '🧩',
      'desc': 'Separar temas y qué está en tu control',
    },
    {
      'id': 'reflexionar',
      'label': 'Reflexionar',
      'icon': '🪞',
      'desc': 'Preguntas con calma y perspectiva',
    },
    {
      'id': 'accion',
      'label': 'Acción',
      'icon': '🚀',
      'desc': 'Micro-pasos de 5-10 minutos',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: modes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final mode = modes[index];
          final isSelected = activeMode == mode['id'];

          return ChoiceChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(mode['icon']!, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Text(
                  mode['label']!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ],
            ),
            selected: isSelected,
            selectedColor: Theme.of(context).colorScheme.primaryContainer,
            labelStyle: TextStyle(
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Colors.grey.shade700,
            ),
            onSelected: (_) => onModeSelected(mode['id']!),
          );
        },
      ),
    );
  }
}
