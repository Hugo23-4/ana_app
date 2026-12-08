import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/notion_page.dart';
import '../../domain/entities/notion_block.dart';
import '../notifiers/notion_workspace_notifier.dart';
import 'notion_page_editor_page.dart';
import 'notion_import_wizard_page.dart';
import '../../../integrations/presentation/notifiers/integrations_notifier.dart';

class NotionHubPage extends StatefulWidget {
  const NotionHubPage({super.key});

  @override
  State<NotionHubPage> createState() => _NotionHubPageState();
}

class _NotionHubPageState extends State<NotionHubPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showNewPageTemplateSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Crear nueva página',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Elige una plantilla para empezar rápidamente o crea una en blanco.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 16),
              _buildTemplateOption(
                ctx,
                emoji: '📄',
                title: 'Página en blanco',
                subtitle: 'Espacio limpio para escribir libremente',
                initialBlocks: null,
              ),
              _buildTemplateOption(
                ctx,
                emoji: '🚀',
                title: 'Sprint / Proyecto',
                subtitle: 'Objetivo, bloques de tareas to-do y notas clave',
                initialBlocks: [
                  const NotionBlock(id: 't1', type: NotionBlockType.heading1, content: 'Sprint & Objetivos'),
                  const NotionBlock(id: 't2', type: NotionBlockType.callout, calloutEmoji: '🎯', content: 'Meta del sprint: Definir entregables y avanzar en el MVP.'),
                  const NotionBlock(id: 't3', type: NotionBlockType.heading2, content: 'Tareas del Sprint'),
                  const NotionBlock(id: 't4', type: NotionBlockType.todo, content: 'Diseñar arquitectura y modelos'),
                  const NotionBlock(id: 't5', type: NotionBlockType.todo, content: 'Implementar interfaz de usuario'),
                  const NotionBlock(id: 't6', type: NotionBlockType.todo, content: 'Ejecutar suite de tests'),
                ],
              ),
              _buildTemplateOption(
                ctx,
                emoji: '📝',
                title: 'Minuta de Reunión',
                subtitle: 'Asistentes, agenda, notas y acuerdos clave',
                initialBlocks: [
                  const NotionBlock(id: 'm1', type: NotionBlockType.heading1, content: 'Reunión de Coordinación'),
                  const NotionBlock(id: 'm2', type: NotionBlockType.callout, calloutEmoji: '🗓️', content: 'Fecha y hora de la sesión.'),
                  const NotionBlock(id: 'm3', type: NotionBlockType.heading2, content: 'Puntos tratados'),
                  const NotionBlock(id: 'm4', type: NotionBlockType.bullet, content: 'Revisión del estado del proyecto'),
                  const NotionBlock(id: 'm5', type: NotionBlockType.bullet, content: 'Identificación de bloqueos y dependencias'),
                  const NotionBlock(id: 'm6', type: NotionBlockType.heading2, content: 'Acuerdos y Próximos Pasos'),
                  const NotionBlock(id: 'm7', type: NotionBlockType.todo, content: 'Enviar resumen a los participantes'),
                ],
              ),
              _buildTemplateOption(
                ctx,
                emoji: '💡',
                title: 'Brainstorming / Ideas',
                subtitle: 'Citas inspiradoras, mapa de ideas y conclusiones',
                initialBlocks: [
                  const NotionBlock(id: 'b1', type: NotionBlockType.heading1, content: 'Sesión de Ideación'),
                  const NotionBlock(id: 'b2', type: NotionBlockType.quote, content: 'Las mejores ideas surgen al combinar perspectivas distintas.'),
                  const NotionBlock(id: 'b3', type: NotionBlockType.heading2, content: 'Ideas Iniciales'),
                  const NotionBlock(id: 'b4', type: NotionBlockType.bullet, content: 'Hipótesis principal a validar'),
                  const NotionBlock(id: 'b5', type: NotionBlockType.bullet, content: 'Alternativas de bajo coste y alto impacto'),
                  const NotionBlock(id: 'b6', type: NotionBlockType.callout, calloutEmoji: '💡', content: 'Conclusión prioritaria acordada.'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateOption(
    BuildContext ctx, {
    required String emoji,
    required String title,
    required String subtitle,
    required List<NotionBlock>? initialBlocks,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 20)),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      contentPadding: EdgeInsets.zero,
      onTap: () async {
        Navigator.pop(ctx);
        final notifier = context.read<NotionWorkspaceNotifier>();
        final page = await notifier.createPage(
          title: title,
          iconEmoji: emoji,
          initialBlocks: initialBlocks,
        );
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NotionPageEditorPage(page: page),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('📓', style: TextStyle(fontSize: 22)),
            SizedBox(width: 8),
            Text(
              'Notion Workspace',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.indigo,
          unselectedLabelColor: Colors.grey.shade600,
          indicatorColor: Colors.indigo,
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard_outlined, size: 20), text: 'Mi Espacio'),
            Tab(icon: Icon(Icons.link, size: 20), text: 'Conectar'),
            Tab(icon: Icon(Icons.file_download_outlined, size: 20), text: 'Importar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyWorkspaceTab(context),
          _buildConnectTab(context),
          _buildImportTab(context),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Nueva Página'),
              onPressed: () => _showNewPageTemplateSheet(context),
            )
          : null,
    );
  }

  // ─── TAB 1: NUESTRO PROPIO NOTION ("MI ESPACIO") ───────────────────────────

  Widget _buildMyWorkspaceTab(BuildContext context) {
    final notifier = context.watch<NotionWorkspaceNotifier>();

    if (notifier.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredPages = notifier.pages.where((p) {
      if (_searchQuery.isEmpty) return true;
      return p.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.blocks.any((b) => b.content.toLowerCase().contains(_searchQuery.toLowerCase()));
    }).toList();

    return Column(
      children: [
        // Barra de búsqueda rápida
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar en páginas y bloques...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
          ),
        ),

        // Lista de páginas
        Expanded(
          child: filteredPages.isEmpty
              ? _buildEmptyWorkspace(context)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filteredPages.length,
                  itemBuilder: (ctx, index) {
                    final page = filteredPages[index];
                    return _buildPageCard(context, page);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPageCard(BuildContext context, NotionPage page) {
    final totalTodos = page.blocks.where((b) => b.type == NotionBlockType.todo).length;
    final doneTodos = page.blocks.where((b) => b.type == NotionBlockType.todo && b.isChecked).length;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NotionPageEditorPage(page: page),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(page.iconEmoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      page.title.isEmpty ? 'Página sin título' : page.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${page.blocks.length} bloques',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                        if (totalTodos > 0) ...[
                          const SizedBox(width: 8),
                          Text(
                            '• $doneTodos/$totalTodos tareas',
                            style: TextStyle(
                              fontSize: 12,
                              color: doneTodos == totalTodos ? Colors.teal : Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyWorkspace(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📓', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            const Text(
              'Tu espacio Notion está listo',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Crea páginas con encabezados, listas to-do interactivas y bloques destacados, o importa tus notas existentes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Crear Primera Página'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final notifier = context.read<NotionWorkspaceNotifier>();
                final page = await notifier.createPage(
                  title: 'Mi Primer Documento',
                  iconEmoji: '🚀',
                  initialBlocks: [
                    const NotionBlock(id: 'b1', type: NotionBlockType.heading1, content: '¡Bienvenido a tu Notion nativo!'),
                    const NotionBlock(id: 'b2', type: NotionBlockType.callout, calloutEmoji: '💡', content: 'Puedes añadir bloques, tareas y listas de viñetas libremente.'),
                    const NotionBlock(id: 'b3', type: NotionBlockType.todo, content: 'Completar mi primera tarea de Notion'),
                  ],
                );
                if (context.mounted) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => NotionPageEditorPage(page: page)));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── TAB 2: CONECTAR NOTION OFICIAL (API) ──────────────────────────────────

  Widget _buildConnectTab(BuildContext context) {
    final integrationsNotifier = context.watch<IntegrationsNotifier>();
    final isConnected = integrationsNotifier.isNotionEnabled;

    final tokenController = TextEditingController();
    final parentController = TextEditingController();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isConnected ? Colors.teal.shade50 : Colors.indigo.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isConnected ? Colors.teal.shade200 : Colors.indigo.shade200),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isConnected ? Colors.teal.shade100 : Colors.indigo.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Text('🔌', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isConnected ? 'Notion Conectado' : 'Notion No Conectado',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isConnected
                          ? 'Tu token de integración está activo. Puedes exportar páginas a tu workspace oficial.'
                          : 'Conecta tu cuenta oficial de Notion mediante tu token de integración (API v1).',
                      style: TextStyle(fontSize: 12.5, color: Colors.grey.shade800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        const Text('Configuración de Credenciales', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 10),

        TextField(
          controller: tokenController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Notion Internal Integration Token',
            hintText: 'secret_xxxxxxxxxxxxxxxxxxxxxxxxxxxxx',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.key),
          ),
        ),

        const SizedBox(height: 12),

        TextField(
          controller: parentController,
          decoration: InputDecoration(
            labelText: 'Parent Page / Database ID por defecto',
            hintText: 'ID de página o base de datos de 32 caracteres',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.folder_open),
          ),
        ),

        const SizedBox(height: 16),

        ElevatedButton.icon(
          icon: const Icon(Icons.save),
          label: const Text('Guardar y Autorizar Conexión'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () async {
            final token = tokenController.text.trim();
            if (token.isNotEmpty) {
              await integrationsNotifier.configureNotion(
                apiToken: token,
                defaultParentId: parentController.text.trim(),
              );
              await integrationsNotifier.toggleIntegration('int_notion', true);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Credenciales de Notion guardadas y conectadas.')),
                );
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Por favor introduce un token válido.')),
              );
            }
          },
        ),

        if (isConnected) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.link_off, color: Colors.red),
            label: const Text('Desconectar Notion', style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              await integrationsNotifier.toggleIntegration('int_notion', false);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notion desconectado.')),
                );
              }
            },
          ),
        ],
      ],
    );
  }

  // ─── TAB 3: IMPORTAR NOTION ────────────────────────────────────────────────

  Widget _buildImportTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber.shade300),
          ),
          child: Row(
            children: [
              const Text('📥', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Importar Espacio de Notion', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    SizedBox(height: 2),
                    Text(
                      'Migra tus notas, tareas y proyectos de Notion a Ana sin perder datos.',
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        const Text('¿Cómo funciona?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 10),

        _buildStepTile('1', 'Exporta en Notion', 'En Notion ve a Configuración ➔ Exportar ➔ Elige "Markdown & CSV".'),
        _buildStepTile('2', 'Pega o carga el contenido', 'Copia el texto del archivo .md o .csv exportado de Notion.'),
        _buildStepTile('3', 'Conversión automática', 'Ana convertirá encabezados, tareas to-do, citas y viñetas en bloques nativos.'),

        const SizedBox(height: 24),

        ElevatedButton.icon(
          icon: const Icon(Icons.auto_fix_high),
          label: const Text('Abrir Asistente de Importación'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotionImportWizardPage()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStepTile(String step, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            child: Text(step, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

