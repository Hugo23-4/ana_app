import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/professional_resource.dart';
import '../../data/services/professional_resources_service.dart';

/// Pantalla del Directorio de Ayuda Profesional de H.A.B.L.A.
///
/// Muestra recursos de salud mental localizados por país:
/// líneas de crisis, directorios de psicólogos y recursos informativos.
///
/// IMPORTANTE: No sustituye atención profesional. Solo informativo.
class ProfessionalHelpPage extends StatefulWidget {
  final String? initialCountryCode;

  const ProfessionalHelpPage({super.key, this.initialCountryCode});

  @override
  State<ProfessionalHelpPage> createState() => _ProfessionalHelpPageState();
}

class _ProfessionalHelpPageState extends State<ProfessionalHelpPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCountry = 'ES';
  String _searchQuery = '';
  ResourceCategory? _filterCategory;

  static const _countries = {
    'ES': '🇪🇸 España',
    'MX': '🇲🇽 México',
    'AR': '🇦🇷 Argentina',
    'CO': '🇨🇴 Colombia',
    'CL': '🇨🇱 Chile',
    'US': '🇺🇸 Estados Unidos',
    'GLOBAL': '🌍 Internacional',
  };

  @override
  void initState() {
    super.initState();
    _selectedCountry = widget.initialCountryCode ?? 'ES';
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ProfessionalResource> get _filteredResources {
    List<ProfessionalResource> resources;
    if (_searchQuery.isNotEmpty) {
      resources = ProfessionalResourcesService.search(_searchQuery);
    } else {
      resources = ProfessionalResourcesService.getResourcesForCountry(_selectedCountry);
    }
    if (_filterCategory != null) {
      resources = resources.where((r) => r.category == _filterCategory).toList();
    }
    return resources;
  }

  List<ProfessionalResource> get _crisisResources {
    return _filteredResources
        .where((r) => r.category == ResourceCategory.crisisLine)
        .toList();
  }

  List<ProfessionalResource> get _otherResources {
    return _filteredResources
        .where((r) => r.category != ResourceCategory.crisisLine)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          _buildAppBar(colorScheme, innerBoxIsScrolled),
        ],
        body: Column(
          children: [
            _buildDisclaimer(colorScheme),
            _buildFilters(colorScheme),
            const SizedBox(height: 4),
            Expanded(child: _buildResourcesList(colorScheme)),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar(ColorScheme colorScheme, bool innerBoxIsScrolled) {
    return SliverAppBar(
      expandedHeight: 140,
      floating: false,
      pinned: true,
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: innerBoxIsScrolled ? 2 : 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded,
            color: colorScheme.onSurface),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Ayuda Profesional',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF6B4FA0).withValues(alpha: 0.15),
                colorScheme.surface,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
              child: Text(
                'Recursos de salud mental verificados',
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: _buildSearchBar(colorScheme),
        ),
      ),
    );
  }

  Widget _buildSearchBar(ColorScheme colorScheme) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: 'Buscar recurso...',
          hintStyle: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.4),
            fontSize: 14,
          ),
          prefixIcon: Icon(Icons.search_rounded,
              color: colorScheme.onSurface.withValues(alpha: 0.5), size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close_rounded,
                      size: 18, color: colorScheme.onSurface.withValues(alpha: 0.5)),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildDisclaimer(ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF6B4FA0).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF6B4FA0).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Text('🌱', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ana puede ayudarte a organizar tus pensamientos, '
              'pero no sustituye a un profesional de salud mental.',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.75),
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(ColorScheme colorScheme) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          // Country selector
          _FilterChip(
            label: _countries[_selectedCountry] ?? _selectedCountry,
            icon: Icons.public_rounded,
            isSelected: true,
            onTap: () => _showCountryPicker(),
            colorScheme: colorScheme,
          ),
          const SizedBox(width: 8),
          // Category filters
          _FilterChip(
            label: 'Todo',
            isSelected: _filterCategory == null,
            onTap: () => setState(() => _filterCategory = null),
            colorScheme: colorScheme,
          ),
          const SizedBox(width: 8),
          ...ResourceCategory.values.map((cat) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _FilterChip(
                  label: '${cat.emoji} ${cat.label}',
                  isSelected: _filterCategory == cat,
                  onTap: () => setState(() => _filterCategory = cat),
                  colorScheme: colorScheme,
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildResourcesList(ColorScheme colorScheme) {
    final crisis = _crisisResources;
    final others = _otherResources;

    if (crisis.isEmpty && others.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔍', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 16),
            Text(
              'No se encontraron recursos',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _filterCategory = null;
                });
              },
              child: const Text('Limpiar filtros'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (crisis.isNotEmpty) ...[
          _SectionHeader(
            label: '🚨 Atención en crisis',
            subtitle: 'Si necesitas ayuda urgente ahora',
            colorScheme: colorScheme,
            isCrisis: true,
          ),
          const SizedBox(height: 8),
          ...crisis.map((r) => _ResourceCard(
                resource: r,
                colorScheme: colorScheme,
                isCrisis: true,
              )),
          const SizedBox(height: 20),
        ],
        if (others.isNotEmpty) ...[
          _SectionHeader(
            label: '🧠 Más recursos',
            subtitle: 'Terapia, información y apoyo',
            colorScheme: colorScheme,
            isCrisis: false,
          ),
          const SizedBox(height: 8),
          ...others.map((r) => _ResourceCard(
                resource: r,
                colorScheme: colorScheme,
                isCrisis: false,
              )),
        ],
      ],
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Selecciona tu país',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            ..._countries.entries.map(
              (e) => ListTile(
                leading: Text(e.value.split(' ').first,
                    style: const TextStyle(fontSize: 22)),
                title: Text(e.value.substring(e.value.indexOf(' ') + 1)),
                selected: _selectedCountry == e.key,
                selectedColor: const Color(0xFF6B4FA0),
                onTap: () {
                  setState(() => _selectedCountry = e.key);
                  Navigator.of(context).pop();
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widgets internos
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final String subtitle;
  final ColorScheme colorScheme;
  final bool isCrisis;

  const _SectionHeader({
    required this.label,
    required this.subtitle,
    required this.colorScheme,
    required this.isCrisis,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isCrisis ? const Color(0xFFD32F2F) : colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final ColorScheme colorScheme;
  final IconData? icon;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.colorScheme,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF6B4FA0)
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF6B4FA0)
                : colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.white : colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final ProfessionalResource resource;
  final ColorScheme colorScheme;
  final bool isCrisis;

  const _ResourceCard({
    required this.resource,
    required this.colorScheme,
    required this.isCrisis,
  });

  Color get _accentColor {
    if (isCrisis) return const Color(0xFFD32F2F);
    switch (resource.category) {
      case ResourceCategory.therapy:
        return const Color(0xFF6B4FA0);
      case ResourceCategory.mentalHealth:
        return const Color(0xFF2E7D9A);
      case ResourceCategory.support:
        return const Color(0xFF388E3C);
      case ResourceCategory.information:
        return const Color(0xFF1565C0);
      default:
        return const Color(0xFF6B4FA0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCrisis
              ? const Color(0xFFD32F2F).withValues(alpha: 0.25)
              : colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            decoration: BoxDecoration(
              color: _accentColor.withValues(alpha: 0.06),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    resource.category.emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resource.name,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (resource.isFree)
                            _Badge(
                              label: 'Gratuito',
                              color: const Color(0xFF388E3C),
                            ),
                          if (resource.isFree) const SizedBox(width: 4),
                          if (resource.is24h)
                            _Badge(label: '24h', color: _accentColor),
                          if (resource.is24h) const SizedBox(width: 4),
                          _Badge(
                            label: resource.category.label,
                            color: _accentColor.withValues(alpha: 0.7),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurface.withValues(alpha: 0.75),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (resource.phone != null)
                      _ActionButton(
                        icon: Icons.phone_rounded,
                        label: resource.phone!,
                        color: const Color(0xFF388E3C),
                        onTap: () => _launchPhone(resource.phone!),
                        onLongPress: () => _copyToClipboard(
                          context,
                          resource.phone!,
                          'Teléfono copiado',
                        ),
                      ),
                    if (resource.whatsapp != null)
                      _ActionButton(
                        icon: Icons.chat_rounded,
                        label: 'WhatsApp',
                        color: const Color(0xFF075E54),
                        onTap: () => _launchWhatsapp(resource.whatsapp!),
                      ),
                    if (resource.website != null)
                      _ActionButton(
                        icon: Icons.open_in_new_rounded,
                        label: 'Web',
                        color: _accentColor,
                        onTap: () => _launchUrl(resource.website!),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _launchPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  void _launchWhatsapp(String number) async {
    final uri =
        Uri.parse('https://wa.me/${number.replaceAll(' ', '').replaceAll('+', '')}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
