# Hoja de Ruta y Preferencias - Ana App

Este documento almacena el estado de cumplimiento del roadmap maestro ([ANA_Product_Evolution_Roadmap_2026.md](file:///c:/Users/Hugo/ana_app/ANA_Product_Evolution_Roadmap_2026.md)), las preferencias del usuario y los próximos pasos.

---

## 🏆 Estado de Cumplimiento del Roadmap ANA 2026+

| Fase / Área | Estado | Detalle Técnico |
|---|---|---|
| **FASE A: Estabilización** | ✅ Completado | Refactorización de 115 errores a 0 errores y 0 advertencias. |
| **FASE B: Auditoría** | ✅ Completado | Gap Analysis y alineación con Clean Architecture (Feature-First). |
| **FASE C: Módulos Core** | ✅ Completado | Shopping, Tasks, Notes, Calendar, Reminders y Finances estabilizados. |
| **FASE D: Core Assistant** | ✅ Completado | `IntentParserService`, `ActionProposal`, `QuickCaptureSheet` modal ("Cuéntaselo a Ana"). |
| **FASE E: Dashboard Today** | ✅ Completado | `DailyBriefingCard` matutino, tarea principal destacada, agenda cronológica y búsqueda global. |
| **FASE F: Projects & Context** | ✅ Completado | `Project`, `ProjectBundle`, `ContextEngine` para consultas transversales y `ProjectDetailPage`. |
| **FASE G: H.A.B.L.A.** | ✅ Completado | Protocolo de crisis (024, 717 003 717, 112), 4 modos, check-in emocional y Diario Emocional. |
| **FASE H: Planning** | ✅ Completado | Plan My Day con descansos reparadores, Weekly Review con detector empático de tareas estancadas. |
| **FASE I: Focus Mode** | ✅ Completado | Temporizador Pomodoro, carretera animada (`FocusProgressRoad`), puntos y rachas diarias. |
| **FASE J: Integraciones (§24)** | ✅ Completado | 7 conectores modulares + Conectores reales Google Calendar API v3 y Notion API v1 con gestión segura de credenciales. |
| **FASE K: Offline-First** | ✅ Completado | Persistencia local ilimitada, `SyncService`, `SyncNotifier` e indicador visual discreto en AppBar. |
| **FASE L: Automatizaciones** | ✅ Completado | Reglas proactivas visibles y revocables con logs auditables (`AutomationRule`, `AutomationLogEntry`). |
| **FASE M: Agent Mode (§26)** | ✅ Completado | Orquestador semanal proactivo (`OrchestrateWeekUseCase`, `WeeklyAgentPlan`), detección de saturación y ejecución selectiva aprobada. |
| **Bóveda Cifrada (§13, §28, §29)** | ✅ Completado | `SecureVaultService` con derivación criptográfica de claves por sal, ofuscación de datos y bloqueo por PIN. |
| **Geolocalización & Contexto (§6, §21, §22, §23)** | ✅ Completado | Clima real con Open-Meteo y geocoding, noticias curadas categorizadas con puente a notas/tareas, geofencing contextual con micro-acciones directas en Dashboard. |
| **Ecosistema Notion** | ✅ Completado | Módulo `notion_workspace`: Propio Notion nativo por bloques, integración API oficial v1 y Asistente de Importación MD/CSV. |
| **FASE N: Release, Assets & Compilación** | ✅ Completado | Iconos adaptativos nativos (anydpi-v26), splash screen con logo vector, app label "Ana", Proguard y build de APK exitoso (`build\app\outputs\flutter-apk\app-debug.apk`). 161 tests pasando. |
| **Speech-to-Text & Voz Nativa (§4, §16, §36)** | ✅ Completado | Permisos Android 11+ `<queries>`, `VoiceRecognitionService` core, soporte locale `es_ES`, integración en Asistente (Push/Tap-to-talk), Quick Capture ("Cuéntaselo a Ana") y H.A.B.L.A. 165 tests pasando. |

---

## 🎯 Próximos Pasos y Decisiones Activas

1. **Conexión de Calendarios Externos (Google Calendar & Calendario del Dispositivo)**:
   - Postpuesto para el cierre final del roadmap según indicación expresa del usuario.

---

## 💡 Preferencias del Usuario
- **Arquitectura**: Clean Architecture (Feature-First) modular, limpia y consistente en todos los módulos (`lib/features/`).
- **Control del Usuario**: "Tú hablas ➔ Ana entiende ➔ Ana organiza ➔ tú confirmas ➔ Ana actúa". Ninguna acción destructiva se ejecuta sin confirmación explícita.
- **Calidad de Código**: Cero errores y cero advertencias de compilación (`flutter analyze`) y 100% de tests pasando (`flutter test`).
- **Memoria Persistente**: Mantener actualizada la carpeta `.agents/memory/` con los cambios y acuerdos de cada sesión.
