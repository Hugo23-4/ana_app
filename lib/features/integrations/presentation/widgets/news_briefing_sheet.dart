import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/news_item.dart';
import '../../../notes/presentation/notifiers/notes_notifier.dart';
import '../../../tasks/presentation/notifiers/task_notifier.dart';

class NewsBriefingSheet extends StatefulWidget {
  final List<NewsItem> news;

  const NewsBriefingSheet({super.key, required this.news});

  static Future<void> show(BuildContext context, List<NewsItem> news) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NewsBriefingSheet(news: news),
    );
  }

  @override
  State<NewsBriefingSheet> createState() => _NewsBriefingSheetState();
}

class _NewsBriefingSheetState extends State<NewsBriefingSheet> {
  String _selectedCategory = 'Todas';

  static const _categories = ['Todas', 'IA & Tech', 'Mercados', 'Productividad', 'España'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final filteredNews = widget.news.where((item) {
      if (_selectedCategory == 'Todas') return true;
      if (_selectedCategory == 'IA & Tech') {
        return item.category.toLowerCase().contains('ia') || item.category.toLowerCase().contains('tec');
      }
      return item.category.toLowerCase().contains(_selectedCategory.toLowerCase());
    }).toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E212E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Text('📰', style: TextStyle(fontSize: 22)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tu briefing de hoy',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Pocos titulares, de fuentes reales. Toca uno para leerlo.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),

          // Filtros rápidos por categoría
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    selected: isSelected,
                    selectedColor: Colors.indigo.withValues(alpha: 0.15),
                    checkmarkColor: Colors.indigo,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          Flexible(
            child: filteredNews.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('No hay noticias en esta categoría. Comprueba tu conexión.')),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: filteredNews.length,
                    itemBuilder: (ctx, index) {
                      final item = filteredNews[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF282C3D) : const Color(0xFFF7F9FC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item.category,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.indigo,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    item.source,
                                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Semantics(
                                link: item.url != null,
                                child: InkWell(
                                  onTap: item.url == null
                                      ? null
                                      : () => launchUrl(
                                            Uri.parse(item.url!),
                                            mode: LaunchMode.externalApplication,
                                          ),
                                  child: Text(
                                    item.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.summary,
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.3),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    icon: const Icon(Icons.note_add_outlined, size: 14),
                                    label: const Text('Guardar en Notas', style: TextStyle(fontSize: 11)),
                                    onPressed: () {
                                      context.read<NotesNotifier>().addTextNote(
                                        '📌 ${item.title}\n\n${item.summary}\n\nFuente: ${item.source} (${item.category})\n${item.url ?? ''}',
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('¡Guardado en tus Notas de Ana! 📝'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    icon: const Icon(Icons.check_box_outlined, size: 14),
                                    label: const Text('Añadir a Tareas', style: TextStyle(fontSize: 11)),
                                    onPressed: () {
                                      context.read<TaskNotifier>().addTask(
                                        'Leer: ${item.title}',
                                        '${item.summary}\n\nFuente: ${item.source} (${item.category})',
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('¡Añadido a tus tareas pendientes! ☑️'),
                                          duration: Duration(seconds: 2),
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
          ),

          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
