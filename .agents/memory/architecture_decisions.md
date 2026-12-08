# Decisiones Técnicas y de Arquitectura - Ana App

Este documento describe las directrices técnicas tomadas para garantizar la estabilidad, mantenibilidad y escalabilidad del proyecto.

---

## 1. Patrón Arquitectónico: Clean Architecture (Feature-First)

En lugar de agrupar por capas a nivel raíz (`screens/`, `repositories/`, `models/`), el proyecto se organiza por módulos funcionales (`features/`):

- **Independencia de Módulos**: Cada funcionalidad (`tasks`, `finances`, `shopping`, etc.) contiene su propio dominio, datos y presentación.
- **Flujo Unidireccional**:
  `Presentation (UI + Notifier)` ➔ `Domain (Use Cases + Entities)` ➔ `Data (Repository Impl + Models + Data Sources)`
- **Desacoplamiento de Firebase**: Las entidades de dominio no dependen de `cloud_firestore` ni `firebase_auth`. Únicamente los modelos en la capa `data/` manejan `Timestamp`, `DocumentSnapshot` y `Map<String, dynamic>`.

---

## 2. Gestión de Estado: Provider + ChangeNotifier

- **Centralización en `main.dart`**: Todos los notifiers principales se instancian en un `MultiProvider` en la raíz de la app, inyectando los casos de uso necesarios.
- **Suscripciones a Streams**: Los notifiers se suscriben automáticamente a los Streams de Firestore en su constructor o método de inicio, manteniendo el estado actualizado en memoria sin requerir peticiones HTTP repetitivas o polling.
- **Consumo en la UI**: Se utiliza `context.watch<T>()` para reconstrucción reactiva en el dashboard o páginas principales, y `context.read<T>()` para ejecutar acciones desde botones y callbacks.

---

## 3. Compatibilidad con el Esquema Existente de Firebase

Para evitar pérdida de datos o migraciones de base de datos costosas:
- **`shopping`**: Reside en `shopping_lists/{userId}/items`.
- **`tasks`**: Colección `tasks`, filtrada por campo `userId`.
- **`notes`**: Colección `notes`, filtrada por campo `userId`. Las imágenes dibujadas se almacenan en Firebase Storage bajo `users/{userId}/notes/{timestamp}.png`.
- **`events`**: Colección `events`, filtrada por campo `userId`.
- **`finances`**: Colección `finances`, filtrada por campo `userId`.
- **`reminders`**: Colección `reminders`, filtrada por campo `userId`.
- **`projects`**: Colección `projects`, filtrada por campo `userId`. Agrupa IDs de tareas, notas, eventos, compras y finanzas sin migrar ni romper colecciones raíz.
- **`habla_sessions`**: Colección `habla_sessions`, filtrada por campo `userId`. Sesiones de conversación guiada y escucha activa con Ana.
- **`habla_journal`**: Colección `habla_journal`, filtrada por campo `userId`. Entradas estructuradas de Diario Emocional y de reflexión personal.
- **`focus_sessions`**: Colección `focus_sessions`, filtrada por campo `userId`. Registro de bloques de concentración, minutos completados, puntos ganados y cálculo de rachas diarias.

---

## 4. Prácticas Seguras de Autenticación
- **Problema Anterior**: Al inicializar repositorios con `final String userId = FirebaseAuth.instance.currentUser!.uid;`, la app lanzaba excepciones `NullCheck operator used on a null value` si el usuario aún no había iniciado sesión o la sesión no se había restaurado.
- **Solución**: Se emplean getters dinámicos:
  ```dart
  String get _currentUserId => _auth.currentUser?.uid ?? '';
  ```
  y los streams verifican si `_currentUserId.isEmpty` retornando streams vacíos (`Stream.value([])`) en lugar de fallar.

---

## 5. Notificaciones Locales y Zonas Horarias
- Ubicación: `lib/core/services/notification_service.dart`.
- Inicialización en `main.dart` antes de `runApp()`.
- Utiliza `AndroidScheduleMode.exactAllowWhileIdle` para compatibilidad con las versiones modernas del plugin `flutter_local_notifications`.

---

## 6. Puentes de Inteligencia Transversal (Cross-Module Bridges)
- **Finance + Shopping Bridge**: Implementado en `ShoppingFinanceBridgeService`. Extrae precios tanto del campo opcional `price` como de lenguaje natural en el nombre o notas del artículo (ej. 'Monitor — 249 €') y ofrece registrar gastos en `FinancesNotifier` con consentimiento explícito y mapeo de categorías inteligente.
- **H.A.B.L.A. ➔ Productividad & Focus**: Permite transformar reflexiones y desahogos en acciones tangibles (`QuickCaptureSheet` con autollenado y propuestas interactivas de tareas/eventos/compras) y bloques de trabajo (`FocusPage`) sin juzgar al usuario y respetando su autonomía.

---

## 7. Arquitectura de Memoria y Privacidad (Secciones 13 y 28)
- **Separación Estricta de Memoria**: Frontera explícita entre App Memory (preferencias locales funcionales), Assistant Memory (contexto útil y hábitos transparentes con derecho al olvido) y H.A.B.L.A. Memory (datos emocionales de alta sensibilidad con soporte para modo efímero "sin rastro" y borrado masivo inmediato en Firestore).
- **Portabilidad y Soberanía de Datos**: Exportación estructurada a formato abierto JSON de todas las entidades del usuario para auditoría o copia de seguridad local.

---

## 8. Motor de Automatizaciones y Reglas Proactivas (Sección 25)
- **Principio Fundamental**: Toda automatización es **visible y revocable**. Ana nunca ejecuta acciones destructivas o cambios silenciosos en la base de datos sin confirmación. Las reglas proponen acciones mediante `AutomationEvaluationResult`, permitiendo al usuario aceptarlas o descartarlas en 1 toque.
- **Colecciones de Firestore**:
  - `automation_rules`: Reglas configuradas por el usuario más las plantillas por defecto (`rule_weekly_review`, `rule_meeting_prep`, `rule_rest_after_focus`, `rule_shopping_finance`, `rule_morning_briefing`).
  - `automation_logs`: Registro histórico y auditable de propuestas evaluadas, ejecutadas o descartadas con marcas temporales y estado de aceptación.
- **Evaluación Contextual**: Desacoplada y pura en `EvaluateAutomationsUseCase`, analizando horarios (ej. domingo 20:00), vísperas de eventos del calendario (reuniones mañana), acumulación de minutos de Focus (descansos reparadores) y compras realizadas.

---

## 9. Seguridad y Reglas en el Servidor (Sección 29)
- **Aislamiento por Usuario**: Archivos `firestore.rules` y `storage.rules` implementados en el raíz y registrados en `firebase.json`.
- **Principio de Mínimo Privilegio**: Solo el propietario autenticado (`request.auth.uid == resource.data.userId` o `request.auth.uid == userId`) puede leer, actualizar o eliminar sus propios documentos o archivos en Storage. Creación denegada si el `userId` no coincide con el token de Firebase Auth.

---

## 10. Design System & Modo Oscuro (Sección 27)
- **Identidad Visual**: Paleta coherente con blanco + azul pastel + gris suave en tema claro, y gris oscuro profundo (`#10121A`) + azul medianoche (`#191C28`) en tema oscuro.
- **Adaptabilidad**: Configurado con `themeMode: ThemeMode.system` en `MaterialApp` para alternar fluidamente según la preferencia del dispositivo, con tipografía clara y microanimaciones suaves.

---

## 11. Arquitectura de Integraciones y Conectores Externos (Secciones 21, 22 y 24)
- **Principio Desacoplado**: Las entidades centrales del dominio (`Event`, `Task`, `Note`) nunca dependen de SDKs de terceros. Los conectores (`lib/features/integrations/`) actúan como adaptadores limpios.
- **Transparencia y Consentimiento**: Cada conector detalla sus permisos específicos (ej. lectura de agenda, ubicación aproximada) y puede ser revocado en cualquier momento desde `IntegrationsPage` con impacto cero en el resto de la aplicación.
- **Información Contextual sin Ruido**:
  - Clima (`WeatherIntegrationService`): Temperatura y avisos de lluvia orientados a eventos al aire libre.
  - Noticias (`NewsIntegrationService`): Máximo 3 titulares clave sintetizados para evitar la sobrecarga informativa en el dashboard.



---

## 12. Arquitectura Offline-First y Resiliencia Local (Sección 30)
- **Persistencia en Disco Ilimitada**: Habilitada a través de `SyncService.configurePersistence()` en `main.dart` utilizando `Settings(persistenceEnabled: true, cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED)`.
- **Cola de Escrituras y Sincronización Automática**: Todas las modificaciones sobre tareas, notas, finanzas, compras, recordatorios y calendario se confirman localmente de inmediato en la base de datos local de SQLite de Firestore y se sincronizan silenciosamente en segundo plano cuando la red se restablece.
- **Transparencia en Tiempo Real**: `SyncNotifier` y `SyncIndicatorBadge` exponen el estado (`synced`, `syncing`, `offline`, `error`) en el AppBar del Dashboard y en Ajustes sin bloquear al usuario.

---

## 13. Observabilidad Ética y Medición de Rendimiento (Sección 32)
- **Minimización de Telemetría**: `ObservabilityService` registra trazas operativas (`PerformanceTrace`) para controlar tiempos de respuesta de generación de planes o parsers.
- **Sanitización Estricta (§28)**: Filtro preventivo en memoria que elimina automáticamente cualquier campo que contenga texto de usuario, contraseñas, correos electrónicos o números sensibles antes de registrar logs.

---

## 14. Internacionalización (i18n) y Soporte Multilenguaje (Sección 35)
- **Arquitectura de Cadenas**: `AppStrings` centraliza las claves traducibles para Español (`es`, idioma nativo) e Inglés (`en`), evitando textos hardcodeados en la UI.
- **Reactividad Global**: `LocaleNotifier` gestiona el idioma activo a través de `Consumer<LocaleNotifier>` en `main.dart`, permitiendo el cambio instantáneo desde la pestaña App de `AssistantSettingsPage` y persistiendo la selección en `MemoryPrivacyService.keyAppLanguage`.
