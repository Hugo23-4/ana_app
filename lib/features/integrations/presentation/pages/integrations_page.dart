import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/integration_account.dart';
import '../notifiers/integrations_notifier.dart';

class IntegrationsPage extends StatelessWidget {
  const IntegrationsPage({super.key});

  void _showPermissionsDialog(
    BuildContext context,
    IntegrationAccount integration,
    IntegrationsNotifier notifier,
  ) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Text(
                  integration.iconEmoji,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Permisos de ${integration.name}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  integration.description,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Permisos requeridos (principio de mínimo privilegio):',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                ...integration.permissions.map(
                  (p) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: Colors.teal,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(p, style: const TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '🔒 Puedes revocar el acceso en cualquier momento. Ana nunca comparte datos con terceros sin tu autorización.',
                    style: TextStyle(fontSize: 11, color: Colors.indigo),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  notifier.toggleIntegration(integration.id, true);

                  if (integration.type == IntegrationType.googleCalendar) {
                    _showGoogleCalendarConfigDialog(context, notifier);
                  } else if (integration.type == IntegrationType.notion) {
                    _showNotionConfigDialog(context, notifier);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${integration.name} conectada correctamente.',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                child: const Text('Autorizar y Conectar'),
              ),
            ],
          ),
    );
  }

  void _showGoogleCalendarConfigDialog(
    BuildContext context,
    IntegrationsNotifier notifier,
  ) {
    final tokenController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Row(
              children: [
                Text('📅', style: TextStyle(fontSize: 22)),
                SizedBox(width: 8),
                Text(
                  'Google Calendar (§24)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Introduce tu token OAuth2 (o Bearer token) para sincronizar tu calendario en tiempo real:',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tokenController,
                  decoration: InputDecoration(
                    labelText: 'OAuth2 Access Token',
                    hintText: 'ya29.a0AfH6SM...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: const Icon(Icons.key, size: 18),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 10),
                Text(
                  'El token se guarda únicamente en tu dispositivo con cifrado local.',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final token = tokenController.text.trim();
                  if (token.isNotEmpty) {
                    await notifier.configureGoogleCalendarToken(token);
                    if (context.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Credenciales de Google Calendar guardadas.',
                          ),
                        ),
                      );
                    }
                  }
                },
                child: const Text('Guardar y Sincronizar'),
              ),
            ],
          ),
    );
  }

  void _showNotionConfigDialog(
    BuildContext context,
    IntegrationsNotifier notifier,
  ) {
    final tokenController = TextEditingController();
    final parentController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Row(
              children: [
                Text('📓', style: TextStyle(fontSize: 22)),
                SizedBox(width: 8),
                Text(
                  'Configurar Notion (§24)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Introduce el Internal Integration Secret de tu integración de Notion:',
                    style: TextStyle(fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tokenController,
                    decoration: InputDecoration(
                      labelText: 'Notion API Token',
                      hintText: 'secret_xxxxxxxxxxxxxxxx...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(Icons.vpn_key, size: 18),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: parentController,
                    decoration: InputDecoration(
                      labelText: 'Parent Page / Database ID (opcional)',
                      hintText: '32 caracteres alfanuméricos',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(Icons.folder_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Permite exportar notas y tareas de Ana a tu espacio de Notion.',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final token = tokenController.text.trim();
                  if (token.isNotEmpty) {
                    await notifier.configureNotion(
                      apiToken: token,
                      defaultParentId: parentController.text.trim(),
                    );
                    if (context.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Credenciales de Notion guardadas.'),
                        ),
                      );
                    }
                  }
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
    );
  }

  void _showChangeCityDialog(BuildContext context, IntegrationsNotifier notifier) {
    final controller = TextEditingController(text: notifier.weather?.city ?? 'Madrid');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Text('🌤️', style: TextStyle(fontSize: 22)),
            SizedBox(width: 8),
            Text('Ciudad Meteorológica', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Indica tu ciudad para recibir previsiones meteorológicas y avisos de lluvia contextuales:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: 'Ciudad o Municipio',
                hintText: 'Ej. Madrid, Barcelona, Valencia...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                prefixIcon: const Icon(Icons.location_city),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            onPressed: () {
              final newCity = controller.text.trim();
              if (newCity.isNotEmpty) {
                notifier.refreshWeather(city: newCity);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<IntegrationsNotifier>();
    final integrations = notifier.integrations;

    final calendarIntegrations =
        integrations
            .where(
              (i) =>
                  i.type == IntegrationType.googleCalendar ||
                  i.type == IntegrationType.appleCalendar ||
                  i.type == IntegrationType.outlook,
            )
            .toList();

    final contextIntegrations =
        integrations
            .where(
              (i) =>
                  i.type == IntegrationType.weather ||
                  i.type == IntegrationType.news,
            )
            .toList();

    final productivityIntegrations =
        integrations
            .where(
              (i) =>
                  i.type == IntegrationType.notion ||
                  i.type == IntegrationType.todoist,
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Integraciones y Servicios'),
        centerTitle: true,
      ),
      body:
          notifier.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                children: [
                  // Banner explicativo de privacidad
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.indigo.shade50, Colors.blue.shade50],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.indigo.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.indigo.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.hub_outlined,
                            color: Colors.indigo,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Conectores Externos (§24)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Conecta calendarios y fuentes de información bajo tu control. Ana no acopla features a proveedores específicos.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Sección 1: Calendarios externos
                  _buildSectionHeader('📅 Calendarios Externos'),
                  const SizedBox(height: 8),
                  ...calendarIntegrations.map(
                    (i) => _buildIntegrationTile(context, i, notifier),
                  ),

                  // Vista previa de sincronización de Google Calendar si está conectado
                  if (notifier.isGoogleCalendarEnabled) ...[
                    const SizedBox(height: 4),
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.blue.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.sync, color: Colors.blue, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              notifier.isSyncingGoogle
                                  ? 'Sincronizando con Google Calendar...'
                                  : '${notifier.googleEvents.length} eventos sincronizados para los próximos 30 días.',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _showGoogleCalendarConfigDialog(context, notifier),
                            child: const Text('Token', style: TextStyle(fontSize: 12)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh, size: 18),
                            onPressed: notifier.isSyncingGoogle ? null : () => notifier.syncGoogleCalendar(),
                            tooltip: 'Sincronizar eventos',
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Sección 2: Información contextual
                  _buildSectionHeader('🌤️ Información y Contexto (§21 & §22)'),
                  const SizedBox(height: 8),
                  ...contextIntegrations.map(
                    (i) => _buildIntegrationTile(context, i, notifier),
                  ),

                  if (notifier.weather != null &&
                      notifier.isWeatherEnabled) ...[
                    const SizedBox(height: 8),
                    Container(
                      margin: const EdgeInsets.only(
                        left: 4,
                        right: 4,
                        bottom: 8,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.amber.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            notifier.weather!.iconEmoji,
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${notifier.weather!.city}: ${notifier.weather!.condition}, ${notifier.weather!.temperatureCelsius.round()}°C • Lluvia: ${notifier.weather!.precipitationChance}%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_location_alt_outlined, size: 18),
                            onPressed: () => _showChangeCityDialog(context, notifier),
                            tooltip: 'Cambiar ciudad',
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh, size: 18),
                            onPressed: () => notifier.refreshWeather(),
                            tooltip: 'Actualizar tiempo',
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Sección 3: Productividad
                  _buildSectionHeader('🚀 Productividad y Notas'),
                  const SizedBox(height: 8),
                  ...productivityIntegrations.map(
                    (i) => _buildIntegrationTile(context, i, notifier),
                  ),

                  // Acceso rápido a configuración de Notion si está conectado
                  if (notifier.isNotionEnabled) ...[
                    const SizedBox(height: 4),
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.purple.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.purple.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.settings,
                            color: Colors.purple,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Notion conectado. Puedes exportar notas y tareas desde sus menús.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed:
                                () =>
                                    _showNotionConfigDialog(context, notifier),
                            child: const Text(
                              'Configurar',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 14,
        color: Colors.indigo,
      ),
    );
  }

  Widget _buildIntegrationTile(
    BuildContext context,
    IntegrationAccount integration,
    IntegrationsNotifier notifier,
  ) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color:
              integration.isConnected
                  ? Colors.teal.withValues(alpha: 0.4)
                  : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:
                integration.isConnected
                    ? Colors.teal.withValues(alpha: 0.1)
                    : Colors.grey.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            integration.iconEmoji,
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                integration.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            if (integration.isConnected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Conectado',
                  style: TextStyle(
                    color: Colors.teal,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          integration.description,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: Switch(
          value: integration.isConnected,
          activeThumbColor: Colors.teal,
          onChanged: (val) {
            if (val) {
              _showPermissionsDialog(context, integration, notifier);
            } else {
              notifier.toggleIntegration(integration.id, false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${integration.name} desconectada.'),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
