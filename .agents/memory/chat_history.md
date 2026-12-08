# Historial de Sesiones y Memoria de Chats - Ana App

Este archivo registra el historial cronológico de las sesiones de chat, los requerimientos del usuario, los problemas encontrados y las soluciones implementadas.

---

## 📅 Sesión: Septiembre 2026

### 1. Petición Inicial del Usuario
- **Objetivo**: Revisar las refactorizaciones previas de la aplicación, ya que el proyecto era antiguo y contenía inconsistencias tras los intentos iniciales de modularización.
- **Elección del Usuario**: Se presentó un plan de dos opciones:
  - *Opción A*: Solo estabilizar los errores existentes sin tocar la estructura.
  - *Opción B*: Completar la migración de **toda la aplicación** a Clean Architecture (Feature-First) siguiendo el modelo iniciado en `features/shopping`.
  - El usuario seleccionó **Opción B**.

### 2. Estado Inicial vs. Estado Final
- **Estado Inicial**:
  - 115 errores de compilación (`flutter analyze`).
  - Archivos fantasma vacíos de 0 bytes (`lib/domain/entities`, `lib/domain/usecases`).
  - Sintaxis rota en pantallas (`floatingActionButton` duplicados o fuera de `Scaffold`, métodos `const` con llamadas dinámicas en gráficos, `copyWith` faltante en `event_model.dart`).
  - Excepciones en tiempo de ejecución por `currentUser!.uid` en variables miembro de repositorios.
  - Métodos inexistentes en streams (`getTasksOnce`).
  - Estructura híbrida dividida entre `lib/presentation/screens`, `lib/data` y `lib/features/shopping`.
- **Estado Final**:
  - **0 errores, 0 advertencias, 0 lints** (`flutter analyze`).
  - Suite de pruebas unitarias (`flutter test`) 100% pasando.
  - Código legado completamente eliminado (`lib/presentation/`, `lib/data/`, `lib/core/models/`).
  - Notificaciones locales centralizadas en `lib/core/services/notification_service.dart`.
  - 9 módulos completos en `lib/features/`: `assistant`, `auth`, `calendar`, `finances`, `home`, `notes`, `reminders`, `shopping`, `tasks`.
  - Inyección de dependencias centralizada en `main.dart` con `MultiProvider` y enrutamiento nominal seguro.
  - Creación del sistema de memoria persistente en `.agents/` y `AGENTS.md`.

---

## 📝 Registro de Tareas y Cambios Clave

| Módulo | Estado | Capas Implementadas | Notas Clave |
|---|---|---|---|
| **Shopping** | ✅ Completado | Domain, Data, Presentation | `ShoppingNotifier` maneja ítems pendientes, comprados y filtros de categorías; páginas de historial y estadísticas. |
| **Tasks** | ✅ Completado | Domain, Data, Presentation | `Task` con estado `completed`, repositorio Firestore reactivo, diálogos con comprobación segura `dialogCtx.mounted`. |
| **Notes** | ✅ Completado | Domain, Data, Presentation | Soporte para notas de texto y notas dibujadas a mano subidas como bytes a Firebase Storage. |
| **Calendar** | ✅ Completado | Domain, Data, Presentation | Calendario interactivo con `table_calendar`, vista anual agrupada por meses, vista de eventos del día. |
| **Finances** | ✅ Completado | Domain, Data, Presentation | Categorías de ingresos y gastos, balances mensuales, gráficos `fl_chart`, exportación a PDF y CSV. |
| **Reminders** | ✅ Completado | Domain, Data, Presentation | Sincronización bidireccional entre documentos Firestore y alarmas del sistema con `flutter_local_notifications`. |
| **Assistant** | ✅ Completado (Fase D) | Domain, Data, Presentation | Clean Architecture completa: `IntentParserService` en lenguaje natural (español), `ActionProposal`, `AssistantNotifier`, `QuickCaptureSheet` modal ("Cuéntaselo a Ana") y confirmación visual antes de persistir. |
| **Auth** | ✅ Completado | Presentation | Formulario reactivo de Login / Registro con creación de perfil en colección `users`. |
| **Home** | ✅ Completado (Fase E) | Presentation | Transformado en dashboard "Today": `DailyBriefingCard` matutino con lectura de voz por TTS, tarea más importante destacada con toggle directo, `TodayAgendaSection` cronológica, `GlobalSearchDelegate` multi-módulo y Quick Capture. |
| **Projects** | ✅ Completado (Fase F) | Domain, Data, Presentation, Core | Módulo unificador `projects`: `Project`, `ProjectBundle`, `ContextEngine` para consultas relacionales transversales, `ProjectNotifier`, catálogo visual `ProjectsPage` y vista 360° `ProjectDetailPage`. |
| **H.A.B.L.A.** | ✅ Completado (Fase G) | Domain, Data, Presentation | Acompañamiento emocional y escucha activa respetando la spec `HABLA_Feature_Spec.md`: protocolo de crisis (024, 717 003 717, 112), 4 modos (*Desahogo, Ordenar, Reflexionar, Acción*), check-in de 6 emociones, borrador y página de `Diario Emocional`. |
| **Focus** | ✅ Completado | Domain, Data, Presentation | Pomodoro y temporizador con selector de tareas, carreteras con coche animado (`FocusProgressRoad`), acumulación de puntos, rachas consecutivas en días, feedback por voz TTS, modal de fin de sesión con invitación a descanso y enlace bidireccional desde H.A.B.L.A. |
| **Weekly Review** | ✅ Completado | Domain, Presentation | Resumen semanal unificado (tareas, gastos, compras, proyectos y Focus), locución TTS del briefing semanal y detector respetuoso de tareas estancadas (`>= 7 o 14 días`) con acciones [Reprogramar], [Eliminar] e [Ignorar] sin juzgar. |

---

## 📅 Sesión: Activación del Roadmap ANA 2026+ (Fases D, E, F, G, Focus Mode y Weekly Review Completadas)
- **Objetivo**: Implementar el documento maestro [ANA_Product_Evolution_Roadmap_2026.md](file:///c:/Users/Hugo/ana_app/ANA_Product_Evolution_Roadmap_2026.md), [HABLA_Feature_Spec.md](file:///c:/Users/Hugo/ana_app/HABLA_Feature_Spec.md), **Focus Mode** y **Weekly Review**.
- **Acciones Realizadas**:
  - Auditoría técnica completa del repositorio real y Gap Analysis.
  - **FASE D Completada**: Core Assistant, Intent Engine, Action Proposals, Quick Capture modal ("Cuéntaselo a Ana").
  - **FASE E Completada**: Dashboard Today, Daily Briefing matutino ("Buenos días"), Timeline de hoy, Búsqueda Global multi-entidad.
  - **FASE F Completada**:
    - Capa de Dominio: [project.dart](file:///c:/Users/Hugo/ana_app/lib/features/projects/domain/entities/project.dart), [project_bundle.dart](file:///c:/Users/Hugo/ana_app/lib/features/projects/domain/entities/project_bundle.dart), [project_repository.dart](file:///c:/Users/Hugo/ana_app/lib/features/projects/domain/repositories/project_repository.dart) y casos de uso (`GetProjects`, `AddProject`, `UpdateProject`, `DeleteProject`, `LinkItemToProject`).
    - Capa de Datos: [project_model.dart](file:///c:/Users/Hugo/ana_app/lib/features/projects/data/models/project_model.dart) y [project_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/projects/data/repositories/project_repository_impl.dart) con vinculación atómica en Firestore.
    - Motor de Contexto: [context_engine.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/context_engine.dart) capaz de responder preguntas contextuales en lenguaje natural (ej. *"¿Cómo va el viaje a Roma?"* relacionando tareas, notas, eventos, compras y finanzas sin alterar colecciones existentes).
    - Capa de Presentación: [project_notifier.dart](file:///c:/Users/Hugo/ana_app/lib/features/projects/presentation/notifiers/project_notifier.dart), [projects_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/projects/presentation/pages/projects_page.dart) y [project_detail_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/projects/presentation/pages/project_detail_page.dart).
    - Integración en [home_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/pages/home_page.dart) con carrusel de proyectos activos, en [global_search_delegate.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/widgets/global_search_delegate.dart) y en [main.dart](file:///c:/Users/Hugo/ana_app/lib/main.dart).
    - Pruebas unitarias completas en [project_and_context_engine_test.dart](file:///c:/Users/Hugo/ana_app/test/project_and_context_engine_test.dart).
  - **FASE G Completada (H.A.B.L.A. & Diario Emocional)**:
    - Principio de seguridad estricto: Ana NO es psicóloga ni médico. Enfoque en escucha empática, orden de ideas y puente opcional a la acción.
    - Detección de riesgo/crisis inmediata con banner de emergencia y números oficiales gratuitos (024, 717 003 717, 112).
    - Modos de conversación: *🌊 Desahogo*, *🧩 Ordenar* (separa lo que está en control de lo que no), *🪞 Reflexionar* y *🚀 Acción* (micro-pasos de 5-10 min).
    - Check-in de 6 estados de ánimo (😄, 🙂, 😐, 😕, 😞, 😣).
    - Borrador inteligente y persistencia en Firestore (`habla_sessions`, `habla_journal`).
    - Páginas [habla_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/habla/presentation/pages/habla_page.dart) y [habla_journal_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/habla/presentation/pages/habla_journal_page.dart), widgets de seguridad y chips de modo.
    - Integración en [main.dart](file:///c:/Users/Hugo/ana_app/lib/main.dart) y [home_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/pages/home_page.dart) (AppBar, menú inferior y grid de módulos).
    - Pruebas unitarias exhaustivas en [habla_feature_test.dart](file:///c:/Users/Hugo/ana_app/test/habla_feature_test.dart).
  - **Focus Mode Completado (Secciones 18 y 19 del Roadmap)**:
    - Entidades [focus_session.dart](file:///c:/Users/Hugo/ana_app/lib/features/focus/domain/entities/focus_session.dart) y [focus_stats.dart](file:///c:/Users/Hugo/ana_app/lib/features/focus/domain/entities/focus_stats.dart).
    - Persistencia en colección Firestore `focus_sessions` y cálculo reactivo de estadísticas (minutos totales, minutos hoy, puntos acumulados, racha en días).
    - [focus_notifier.dart](file:///c:/Users/Hugo/ana_app/lib/features/focus/presentation/notifiers/focus_notifier.dart) gestionando estados `idle`, `running`, `paused`, `completed`, selector de tarea y locución TTS.
    - [focus_progress_road.dart](file:///c:/Users/Hugo/ana_app/lib/features/focus/presentation/widgets/focus_progress_road.dart): visualización del coche animado avanzando sobre la carretera según el porcentaje completado hasta la meta con bonificación de puntos.
    - [task_picker_sheet.dart](file:///c:/Users/Hugo/ana_app/lib/features/focus/presentation/widgets/task_picker_sheet.dart) para elegir una tarea pendiente de Ana o escribir un objetivo personalizado.
    - Conexión **H.A.B.L.A. ➔ Focus**: botón directo en `habla_page.dart` que pasa la primera acción pendiente detectada al modo Focus.
    - Integración en `home_page.dart` y ruta `/focus` en `main.dart`.
    - Pruebas unitarias completas en [focus_feature_test.dart](file:///c:/Users/Hugo/ana_app/test/focus_feature_test.dart).
  - **Weekly Review Completada (Sección 14 del Roadmap)**:
    - Entidad [weekly_summary.dart](file:///c:/Users/Hugo/ana_app/lib/features/weekly_review/domain/entities/weekly_summary.dart) y caso de uso [generate_weekly_review_usecase.dart](file:///c:/Users/Hugo/ana_app/lib/features/weekly_review/domain/usecases/generate_weekly_review_usecase.dart).
    - Agregación semanal de métricas: tareas completadas vs pendientes, compras realizadas, gastos de la semana, proyectos activos y minutos de Focus.
    - Detección de tareas estancadas (tareas pendientes desde hace `>= 7 o 14 días`) presentadas de forma empática sin juzgar con 3 opciones: [Reprogramar para hoy], [Eliminar] e [Ignorar/Mantener].
    - Locución hablada del resumen semanal mediante TTS.
    - Pantalla [weekly_review_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/weekly_review/presentation/pages/weekly_review_page.dart), tarjetas [weekly_metric_card.dart](file:///c:/Users/Hugo/ana_app/lib/features/weekly_review/presentation/widgets/weekly_metric_card.dart) y [stagnant_task_card.dart](file:///c:/Users/Hugo/ana_app/lib/features/weekly_review/presentation/widgets/stagnant_task_card.dart).
    - Integración en AppBar, menú flotante y grid de `home_page.dart`, y ruta `/revision-semanal` en `main.dart`.
    - Pruebas unitarias exhaustivas en [weekly_review_test.dart](file:///c:/Users/Hugo/ana_app/test/weekly_review_test.dart).
  - **Plan My Day & Smart Scheduling Completado (Secciones 8 y 9 del Roadmap)**:
    - Entidades [day_schedule_block.dart](file:///c:/Users/Hugo/ana_app/lib/features/plan_my_day/domain/entities/day_schedule_block.dart) y [day_plan_proposal.dart](file:///c:/Users/Hugo/ana_app/lib/features/plan_my_day/domain/entities/day_plan_proposal.dart).
    - Caso de uso inteligente [generate_day_plan_usecase.dart](file:///c:/Users/Hugo/ana_app/lib/features/plan_my_day/domain/usecases/generate_day_plan_usecase.dart):
      - Descompone entradas compuestas en lenguaje natural (ej. *"Tengo que estudiar, hacer la compra, entrenar y terminar el informe"*).
      - Si el prompt está vacío, selecciona inteligentemente las tareas pendientes del usuario.
      - Incrusta los eventos fijos del calendario de hoy sin solapamientos.
      - Inserta automáticamente descansos reparadores (20 min) entre bloques de alta demanda cognitiva.
      - Es 100% no destructivo: genera una propuesta interactiva para que el usuario confirme antes de persistir nada.
    - Interfaz y widgets: [day_schedule_timeline.dart](file:///c:/Users/Hugo/ana_app/lib/features/plan_my_day/presentation/widgets/day_schedule_timeline.dart) con línea de tiempo vertical estilizada, códigos de color y badges; [plan_my_day_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/plan_my_day/presentation/pages/plan_my_day_page.dart) con lectura por voz TTS de la propuesta del día, chips de sugerencias rápidas y botones de acción ("Fijar en Calendario" y "Empezar Focus").
    - Conexión con el Dashboard matutino: el botón "Planificar día" en [daily_briefing_card.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/widgets/daily_briefing_card.dart) y en [home_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/pages/home_page.dart) navega directamente a la experiencia de planificación.
    - Integración en [main.dart](file:///c:/Users/Hugo/ana_app/lib/main.dart) con ruta `/plan-my-day`.
    - Pruebas unitarias completas en [plan_my_day_test.dart](file:///c:/Users/Hugo/ana_app/test/plan_my_day_test.dart).
  - **Finance + Shopping Bridge Completado (Sección 15 del Roadmap)**:
    - Extensión de la entidad [shopping_item.dart](file:///c:/Users/Hugo/ana_app/lib/features/shopping/domain/entities/shopping_item.dart) y modelo [shopping_item_model.dart](file:///c:/Users/Hugo/ana_app/lib/features/shopping/data/models/shopping_item_model.dart) con soporte opcional y retrocompatible para campo `price` y método `copyWith`.
    - Servicio inteligente [shopping_finance_bridge_service.dart](file:///c:/Users/Hugo/ana_app/lib/features/shopping/domain/services/shopping_finance_bridge_service.dart):
      - Extracción de precios tanto del campo explícito como de lenguaje natural en el nombre o notas del artículo (ej. `"Monitor — 249 €"`, `"15,50 eur"`, `"€ 45.99"`).
      - Mapeo semántico de categorías de compras a finanzas (`Tecnología` ➔ `Electrónica`, `Alimentación` ➔ `Comida`, `Hogar` ➔ `Hogar`, etc.).
      - Propuesta modal no intrusiva con consentimiento explícito al marcar un artículo como comprado: permite registrar automáticamente el gasto en `FinancesNotifier` o mantenerlo solo como comprado.
    - Actualización de la interfaz en [shopping_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/shopping/presentation/pages/shopping_page.dart) con editor de precio estimado, badge visual de precio por artículo y activación reactiva del modal de propuesta al marcar comprado.
    - Mejora en [purchase_stats_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/shopping/presentation/pages/purchase_stats_page.dart) y [purchase_history_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/shopping/presentation/pages/purchase_history_page.dart) con cálculo y visualización del gasto acumulado del mes.
    - Pruebas unitarias exhaustivas en [shopping_finance_bridge_test.dart](file:///c:/Users/Hugo/ana_app/test/shopping_finance_bridge_test.dart).
  - **H.A.B.L.A. ➔ Productividad Completado (Sección 17 del Roadmap)**:
    - Puente directo entre desahogo emocional y acción en [habla_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/habla/presentation/pages/habla_page.dart): botón `Organizar en Ana` que toma los ítems y acciones pendientes detectadas por la IA y abre [quick_capture_sheet.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/presentation/widgets/quick_capture_sheet.dart) con prellenado automático y procesamiento de propuestas en 1 solo toque.
  - **Arquitectura de Memoria y Centro de Privacidad Completados (Secciones 13 y 28 del Roadmap)**:
    - Servicio transversal [memory_privacy_service.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/memory_privacy_service.dart) con separación estricta en 4 pilares:
      - **Memoria de la App**: Preferencias funcionales (push-to-talk, velocidad de locución TTS, sugerencias cruzadas activadas).
      - **Memoria del Asistente**: Transparencia total donde el usuario puede consultar, añadir manualmente y eliminar hechos/preferencias aprendidos sobre sus hábitos, con opción de olvido total (*derecho al olvido*).
      - **Memoria de H.A.B.L.A.**: Controles reforzados con *Modo efímero / Sin rastro* (las conversaciones no se persisten en Firebase) y botones de eliminación irreversible tanto de sesiones como del Diario Emocional.
      - **Portabilidad de Datos Soberana**: Generador estructurado de exportación completa en JSON que recopila tareas, compras, finanzas, eventos, notas, proyectos, diario y estadísticas de Focus con vista previa y copia al portapapeles.
    - Transformación de [assistant_settings_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/presentation/pages/assistant_settings_page.dart) en un panel de control con 4 pestañas interactivas: *App, Memoria, Privacidad y Exportar*.
    - Integración de rutas `/ajustes` y `/privacidad` en [main.dart](file:///c:/Users/Hugo/ana_app/lib/main.dart), y accesos directos desde el AppBar y el menú rápido de [home_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/pages/home_page.dart).
    - Pruebas unitarias completas en [memory_privacy_service_test.dart](file:///c:/Users/Hugo/ana_app/test/memory_privacy_service_test.dart).
  - **Motor de Reglas y Automatizaciones Proactivas Completado (Sección 25 del Roadmap)**:
    - Principio rector: Toda automatización es **visible y revocable**. Ana propone comportamientos y acciones antes de ejecutarlas; nunca toma acciones destructivas por su cuenta sin consentimiento previo.
    - Capa de Dominio:
      - Entidades [automation_rule.dart](file:///c:/Users/Hugo/ana_app/lib/features/automations/domain/entities/automation_rule.dart) (`AutomationRule`, `AutomationLogEntry`, disparadores `AutomationTriggerType` y acciones `AutomationActionType`).
      - Casos de uso: `GetAutomationRulesUseCase`, `ToggleAutomationRuleUseCase`, `EvaluateAutomationsUseCase`.
    - Capa de Datos:
      - Modelo [automation_rule_model.dart](file:///c:/Users/Hugo/ana_app/lib/features/automations/data/models/automation_rule_model.dart) con serialización a Firestore.
      - Repositorio [automation_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/automations/data/repositories/automation_repository_impl.dart) cargando 5 plantillas proactivas por defecto (resumen dominical 20:00, preparación previa de reuniones, descanso tras 50 min de Focus, puente compras-finanzas y briefing matutino), con persistencia de reglas personalizadas y registro auditable en `automation_logs`.
    - Capa de Presentación:
      - [automation_notifier.dart](file:///c:/Users/Hugo/ana_app/lib/features/automations/presentation/notifiers/automation_notifier.dart): gestión reactiva de reglas, evaluación proactiva según contexto de tiempo/calendario/focus y registro auditable de decisiones del usuario.
      - [automations_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/automations/presentation/pages/automations_page.dart): interruptores visibles para activar/revocar cualquier regla, creación de reglas a medida, banners de propuestas pendientes de confirmación e historial completo de auditoría.
    - Integración y Accesos:
      - Inyección en [main.dart](file:///c:/Users/Hugo/ana_app/lib/main.dart) con ruta `/automatizaciones`.
      - Accesos directos en [home_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/pages/home_page.dart) (menú inferior de acciones y grid interactivo de módulos).
    - Pruebas Unitarias & Validación:
      - Suite dedicada en [automations_engine_test.dart](file:///c:/Users/Hugo/ana_app/test/automations_engine_test.dart) evaluando disparadores de tiempo, vísperas de calendario, aceptación de propuestas y generación de logs.
  - **Agent Mode: "Ana, organiza mi semana" (Sección 26 del Roadmap)**:
    - Reconocimiento de intención `UserIntentType.organizeWeek` en [intent_parser_service.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/data/services/intent_parser_service.dart) con soporte para variantes en lenguaje natural (*"organiza mi semana"*, *"planifica mi semana"*, *"revisión semanal"*).
    - Enlace fluido con [quick_capture_sheet.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/presentation/widgets/quick_capture_sheet.dart) con navegación a `/revision-semanal` al confirmar, respetando el principio de confirmación del usuario antes de ejecutar.
    - Test unitario dedicado añadido en [assistant_intent_engine_test.dart](file:///c:/Users/Hugo/ana_app/test/assistant_intent_engine_test.dart).
  - **Design System: Dark & Light Mode Coherente (Sección 27 del Roadmap)**:
    - Configuración de tema oscuro (`darkTheme`) en [main.dart](file:///c:/Users/Hugo/ana_app/lib/main.dart) con fondo oscuro profundo (`#10121A`), superficies de tarjetas (`#191C28`), acento índigo y `ThemeMode.system` para adaptación automática.
    - Persistencia de `keyThemeMode` añadida a [memory_privacy_service.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/memory_privacy_service.dart).
  - **Auditoría de Seguridad y Reglas de Firebase (Sección 29 del Roadmap)**:
    - Creación de [firestore.rules](file:///c:/Users/Hugo/ana_app/firestore.rules): aislamiento estricto por usuario con principio de mínimo privilegio (`isOwner(userId)` para subcolecciones y colecciones raíz).
    - Creación de [storage.rules](file:///c:/Users/Hugo/ana_app/storage.rules): acceso de lectura y escritura restringido exclusivamente al propietario autenticado bajo `users/{userId}/**` para notas dibujadas.
    - Configuración registrada y enlazada en [firebase.json](file:///c:/Users/Hugo/ana_app/firebase.json).
  - **Arquitectura de Integraciones, Clima y Noticias (Secciones 21, 22 y 24 del Roadmap)**:
    - **Principio Desacoplado**: Conectores externos modulares (`lib/features/integrations/`) sin atar las funcionalidades internas a proveedores propietarios.
    - Capa de Dominio:
      - Entidades [integration_account.dart](file:///c:/Users/Hugo/ana_app/lib/features/integrations/domain/entities/integration_account.dart) (`IntegrationAccount`, tipos `googleCalendar`, `appleCalendar`, `outlook`, `weather`, `news`, `notion`, `todoist`), [weather_info.dart](file:///c:/Users/Hugo/ana_app/lib/features/integrations/domain/entities/weather_info.dart) y [news_item.dart](file:///c:/Users/Hugo/ana_app/lib/features/integrations/domain/entities/news_item.dart).
      - Casos de uso: `GetIntegrationsUseCase`, `ToggleIntegrationUseCase`, `GetWeatherContextUseCase`, `GetNewsBriefingUseCase`.
    - Capa de Datos:
      - Repositorio [integrations_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/integrations/data/repositories/integrations_repository_impl.dart) con lista de 7 conectores predefinidos y persistencia por usuario en Firestore.
      - Servicios respetuosos con la privacidad [weather_integration_service.dart](file:///c:/Users/Hugo/ana_app/lib/features/integrations/data/services/weather_integration_service.dart) (temperatura, previsión y avisos de lluvia contextuales) y [news_integration_service.dart](file:///c:/Users/Hugo/ana_app/lib/features/integrations/data/services/news_integration_service.dart) (máximo 3 titulares sintetizados de tecnología, mercados y ciencia sin rastreo).
    - Capa de Presentación:
      - [integrations_notifier.dart](file:///c:/Users/Hugo/ana_app/lib/features/integrations/presentation/notifiers/integrations_notifier.dart) con control reactivo de conexiones y refresco automático.
      - Pantalla [integrations_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/integrations/presentation/pages/integrations_page.dart) con diálogo de permisos granulares, conmutadores instantáneos para revocar o conectar servicios y vista previa del tiempo.
      - Hoja modal [news_briefing_sheet.dart](file:///c:/Users/Hugo/ana_app/lib/features/integrations/presentation/widgets/news_briefing_sheet.dart) con los 3 titulares clave.
      - Integración no intrusiva en [daily_briefing_card.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/widgets/daily_briefing_card.dart) con badges de clima y noticias, y locución hablada TTS contextual ("En Madrid hace 21 grados y está soleado").
      - Accesos en [main.dart](file:///c:/Users/Hugo/ana_app/lib/main.dart) (`/integraciones`), [home_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/pages/home_page.dart) y [assistant_settings_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/presentation/pages/assistant_settings_page.dart).
    - Pruebas Unitarias & Validación:
      - Suite dedicada en [integrations_feature_test.dart](file:///c:/Users/Hugo/ana_app/test/integrations_feature_test.dart) (5 tests unitarios).
  - **Calidad de Código**: **0 errores y 0 advertencias** en `flutter analyze`, 100% pruebas pasando (**54/54 tests unitarios** distribuidos en 10 suites).




   - **Arquitectura Offline-First y Sincronización Transparente (Sección 30 del Roadmap)**:
     - Persistencia de Firestore configurada con almacenamiento local ilimitado (`SyncService.configurePersistence()`).
     - Servicios [sync_service.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/sync_service.dart) y [sync_notifier.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/sync_notifier.dart) gestionando estados `synced`, `syncing`, `offline`, `error` y comprobación periódica/manual.
     - Indicador visual [sync_indicator_badge.dart](file:///c:/Users/Hugo/ana_app/lib/core/widgets/sync_indicator_badge.dart) integrado en el AppBar de `HomePage` con modal informativo sobre la garantía offline-first y botón de comprobación.
     - Azulejo de sincronización integrado en la pestaña App de `AssistantSettingsPage`.
   - **Observabilidad y Telemetría Ética (Sección 32 del Roadmap)**:
     - Servicio [observability_service.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/observability_service.dart) y trazas `PerformanceTrace` para medición de tiempos de ejecución y registro seguro de fallos.
     - Cumplimiento estricto con el principio de minimización y privacidad (§28): sanitización automática que redacta credenciales, contraseñas, correos y contenido de usuario.
   - **Internacionalización y Preparación Multilenguaje (Sección 35 del Roadmap)**:
     - Catálogo de textos [app_strings.dart](file:///c:/Users/Hugo/ana_app/lib/core/localization/app_strings.dart) con soporte completo para Español (`es`, predeterminado) e Inglés (`en`).
     - [locale_notifier.dart](file:///c:/Users/Hugo/ana_app/lib/core/localization/locale_notifier.dart) persistido mediante `MemoryPrivacyService.keyAppLanguage`.
     - Selector desplegable de idioma en `AssistantSettingsPage` y reactividad global en `MaterialApp` de `main.dart`.
   - **Batería de Ambigüedad en Procesamiento de Lenguaje Natural (Sección 31 del Roadmap)**:
     - Soporte para frases ambiguas y coloquiales en [intent_parser_service.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/data/services/intent_parser_service.dart) (*"llámame para..."*, *"avísame para..."*, *"despiértame..."*).
      - Validación del caso exacto del Roadmap §31: *"mañana a las 8 llámame para llamar al dentista"* -> `createReminder`, mañana a las 08:00, título *"Llamar al dentista"*.

    - **Blindaje del Módulo de Recordatorios y Notificaciones (FASE N - Release)**:
      - Configuración de permisos nativos en [AndroidManifest.xml](file:///c:/Users/Hugo/ana_app/android/app/src/main/AndroidManifest.xml) para Android 13+ (`POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `INTERNET`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`).
      - Soporte para iOS y macOS en [notification_service.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/notification_service.dart) mediante `DarwinInitializationSettings`, junto con solicitud en tiempo de ejecución de permisos de notificaciones y alarmas exactas.
      - [reminder_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/reminders/data/repositories/reminder_repository_impl.dart): inyección de dependencias opcional para Firestore y Auth, y cálculo de identificadores seguros de notificación de 31 bits positivos (`_toSafeNotificationId`).
      - [reminders_notifier.dart](file:///c:/Users/Hugo/ana_app/lib/features/reminders/presentation/notifiers/reminders_notifier.dart): protección contra emisiones asíncronas tras `dispose()`.
      - Suite de pruebas [reminders_feature_test.dart](file:///c:/Users/Hugo/ana_app/test/reminders_feature_test.dart) (5 tests unitarios).

    - **Deserialización Polimórfica de Fechas & Blindaje contra Fallos de Formato**:
      - Implementación del helper estático `_parseDate(dynamic value)` en todos los modelos de datos: [task_model.dart](file:///c:/Users/Hugo/ana_app/lib/features/tasks/data/models/task_model.dart), [note_model.dart](file:///c:/Users/Hugo/ana_app/lib/features/notes/data/models/note_model.dart), [event_model.dart](file:///c:/Users/Hugo/ana_app/lib/features/calendar/data/models/event_model.dart), [finance_entry_model.dart](file:///c:/Users/Hugo/ana_app/lib/features/finances/data/models/finance_entry_model.dart), [shopping_item_model.dart](file:///c:/Users/Hugo/ana_app/lib/features/shopping/data/models/shopping_item_model.dart) y [reminder_model.dart](file:///c:/Users/Hugo/ana_app/lib/features/reminders/data/models/reminder_model.dart).
      - Manejo transparente e inmune a fallos de Firestore `Timestamp`, cadenas ISO 8601 (`String`) y objetos `DateTime`.
      - Factoría desacoplada `fromMap` en `ReminderModel` y `FinanceEntryModel` para pruebas unitarias sin dependencias externas.
      - Corrección de aserción en `DropdownButtonFormField` en [create_or_edit_finance_entry_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/finances/presentation/pages/create_or_edit_finance_entry_page.dart) mediante inyección dinámica de categoría activa, permitiendo categorías originadas por el puente de compras o NLP sin romper la interfaz.
      - Alineación estricta de rutas de Storage para notas en [note_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/notes/data/repositories/note_repository_impl.dart) y [storage.rules](file:///c:/Users/Hugo/ana_app/storage.rules).

    - **Despliegue Web Dedicado y Facilidades de Prueba en Navegador**:
      - Despliegue en servidor local en puerto 8080 (`http://localhost:8080/`) y apertura automática en el navegador predeterminado.
      - Incorporación en [auth_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/auth/presentation/pages/auth_page.dart) de botón *"Entrar como Invitado (Modo Demo)"* (`signInAnonymously()`) y botón *"Rellenar cuenta de prueba rápida"* para agilizar pruebas manuales.
      - Ampliación de sugerencias interactivas en [quick_capture_sheet.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/presentation/widgets/quick_capture_sheet.dart) con chips para *"Ana, organiza mi semana"* y *"Planifica mi día"*.
      - Blindaje de `kIsWeb` en [notification_service.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/notification_service.dart) y [sync_service.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/sync_service.dart) para ejecución web sin excepciones de canal nativo ni de `dart:io`.

    - **Lanzamiento y Ejecución en Emulador Android Pixel 8 (API 36)**:
      - Detención limpia del servidor web local y arranque del emulador AVD `Pixel_8_API_36` con DNS servers explícitos (`8.8.8.8, 1.1.1.1`).
      - Actualización de compatibilidad de Gradle y Kotlin: plugin Kotlin a `2.1.0` en [settings.gradle.kts](file:///c:/Users/Hugo/ana_app/android/settings.gradle.kts) y NDK `28.2.13676358` en [build.gradle.kts](file:///c:/Users/Hugo/ana_app/android/app/build.gradle.kts).
      - Ejecución nativa exitosa con `flutter run -d emulator-5554`.
      - Pruebas interactivas end-to-end verificadas visualmente con capturas de pantalla: renderizado de Daily Briefing, activación del modal "Cuéntaselo a Ana", procesamiento inteligente con NLP ("Llevar cámara al taller el jueves y comprar batería") descomponiéndolas en Evento y Compra simultáneos.

    - **Arquitectura de Autenticación Resiliente y Blindaje de Inicio de Sesión Móvil (§7 del Roadmap)**:
      - **Diagnóstico del problema**: En dispositivos móviles físicos y emuladores, si no hay conexión a los servidores de Firebase o la cuenta no ha sido registrada previamente en la consola de Firebase, `signInWithEmailAndPassword` o `signInAnonymously` fallaban bloqueando la pantalla con error de red (`network-request-failed`, `invalid-credential` o `user-not-found`). Además, el enrutador de `main.dart` dependía exclusivamente de `FirebaseAuth.authStateChanges()`, sin soportar un estado de invitado persistente.
      - **Creación de [auth_notifier.dart](file:///c:/Users/Hugo/ana_app/lib/features/auth/presentation/notifiers/auth_notifier.dart)**:
        - Integra Clean Architecture al módulo de autenticación con `ChangeNotifier`.
        - Soporte para sesión dual: Firebase Auth nativo y Modo Invitado/Demo persistido con `SharedPreferences`.
        - Mapeo inteligente de códigos de error de Firebase a español con acciones recomendadas (`suggestedAction`: `'register'` y `'offline'`).
        - Getters tolerantes a nulos (`userDisplayName`, `isAuthenticated`, `isGuestMode`).
      - **Rediseño Reactivo de [auth_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/auth/presentation/pages/auth_page.dart)**:
        - Botón directo `⚡ Modo Demo` en el AppBar para saltar el login con un solo toque.
        - Tarjeta destacada de *"Entrar como Invitado (Modo Demo)"* con acceso 100% garantizado sin registro.
        - Botón para autocompletar credenciales de prueba (`demo@ana.app`).
        - Alternador para ver/ocultar contraseña con icono de ojo para facilitar la escritura en teclados móviles.
        - Banner inteligente que, en caso de error, ofrece solución en 1 toque (ej. si el usuario no existe: *"¿Registrar cuenta con estos datos?"*; si no hay red: *"Entrar en Modo Sin Conexión"*).
      - **Centralización en [main.dart](file:///c:/Users/Hugo/ana_app/lib/main.dart) y [home_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/pages/home_page.dart)**:
        - `MaterialApp.home` gestionado reactivamente por `Consumer<AuthNotifier>`, garantizando que el usuario siempre entre al Dashboard (`HomePage`) sin recargas ni bloqueos.
        - Tarjeta de información de sesión y botón de cierre de sesión seguro incorporados también en [assistant_settings_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/presentation/pages/assistant_settings_page.dart).
    - **Evolución Visual, Micro-Animaciones y Armonía Estética (§3, §4, §5 & Dashboard)**:
      - **Descongestión y Rediseño Elegante del AppBar en [home_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/pages/home_page.dart)**:
        - Se redujo el apiñamiento anterior de 7 botones adyacentes a un diseño equilibrado y moderno:
          - Logo con gradiente índigo/violeta y badge `AutoAwesome` acompañado del título *"Ana"* y subtítulo *"Tu Asistente Personal"*.
          - Acciones primarias directas: `SyncIndicatorBadge` (estado online/offline), Búsqueda Global (`Icons.search_rounded`) y Asistente por Voz (`Icons.mic_none_rounded`).
          - Menú principal integrado con `PopupMenuButton` conteniendo encabezado de cuenta activa/invitado, enlaces directos a *H.A.B.L.A.*, *Revisión semanal*, *Planificar día con IA*, separadores limpios, *Ajustes y Privacidad* y *Cerrar sesión* en color distintivo.
      - **Micro-Animaciones en Métricas y Progreso**:
        - `_buildProgressCard` ahora utiliza `TweenAnimationBuilder<double>` para animar suavemente la barra de progreso lineal al cargarse o cambiar de valor (curva `Curves.easeOutCubic`, 800ms), visualización de badge porcentual dinámico (`${(val * 100).round()}%`) y contenedor squircle moderno con navegación al tocar la tarjeta (`/tareas`, `/compras`).
        - Tarjeta de *Balance mensual* rediseñada con badge de tendencia monetaria (`↑ / ↓`), desglose de ingresos/gastos y acceso inmediato a finanzas.
      - **Elevación Estética de [daily_briefing_card.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/widgets/daily_briefing_card.dart)**:
        - Fondo con degradado sutil (`Color(0xFFF8FAFF)` a `Color(0xFFEEF2FF)` en modo claro y tonos pizarra/azul en modo oscuro) con bordes suaves y sombra difusa.
        - Icono solar con gradiente ámbar radiante y botón táctil de reproducción por voz TTS con tooltip y contenedor redondeado.
        - Chips interactivos con bordes estilizados para tiempo meteorológico (cian), noticias (ámbar) y conteo de tareas, compras y recordatorios.
        - Botón proactivo *"✨ Planificar día"* con gradiente y elevación.
      - **Refactorización de la Agenda Inmediata en [today_agenda_section.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/widgets/today_agenda_section.dart)**:
        - Tarjetas estilo timeline con píldora coloreada para la hora (`HH:mm`), icono redondeado y navegación al calendario o recordatorios.
        - Estado vacío cálido y amigable *"Todo despejado para hoy"*.
      - **Grid Simétrico y Responsivo de Módulos**:
        - Sustituido el `Wrap` de ancho fijo que se desalineaba por un `LayoutBuilder` dinámico que calcula exactamente el 50% del ancho disponible, mostrando 2 columnas perfectas de tarjetas de acceso rápido con icono, texto en negrita y chevrón sutil.
      - **Verificación en Emulador Pixel 8 (`emulator-5554`)**:
        - Hot reload aplicado exitosamente en segundo plano.
        - Capturas visuales registradas en los artefactos `pixel8_visual_harmony.png`, `pixel8_modules_scrolled.png` y `pixel8_popup_opened.png`.
      - **Salud del Proyecto**:
        - **0 errores, 0 advertencias** en `flutter analyze`.
        - **76/76 pruebas unitarias pasando (100%)** en `flutter test`.

    - **Implementación de Fase M (Agent Mode - §26 del Roadmap)**:
      - Creación de entidades [agent_action_proposal.dart](file:///c:/Users/Hugo/ana_app/lib/features/agent/domain/entities/agent_action_proposal.dart) (`AgentActionProposal`, `WeeklyAgentPlan`).
      - Creación de casos de uso puros [orchestrate_week_usecase.dart](file:///c:/Users/Hugo/ana_app/lib/features/agent/domain/usecases/orchestrate_week_usecase.dart) y [execute_agent_plan_usecase.dart](file:///c:/Users/Hugo/ana_app/lib/features/agent/domain/usecases/execute_agent_plan_usecase.dart) con detección proactiva de saturación de reuniones, pausas restaurativas, empaquetado de proyectos y ejecución selectiva aprobada por el usuario.
      - Notifier y UI reactiva en [agent_notifier.dart](file:///c:/Users/Hugo/ana_app/lib/features/agent/presentation/notifiers/agent_notifier.dart) y [agent_orchestrator_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/agent/presentation/pages/agent_orchestrator_page.dart) con registro de auditoría (`AuditLog`).
      - Batería de 5 pruebas unitarias en [agent_mode_test.dart](file:///c:/Users/Hugo/ana_app/test/agent_mode_test.dart) pasando al 100%.

    - **Bóveda Cifrada y Privacidad Ultra-Segura (§13, §28, §29 del Roadmap)**:
      - Creación de [secure_vault_service.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/secure_vault_service.dart) con derivación criptográfica de claves por sal (`salted sha256`), bloqueo/desbloqueo reactivo, gestión de PIN de sesión y ofuscación de datos sensibles (`maskForPrivacy`).
      - Integración de UI interactiva de la Bóveda en [assistant_settings_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/presentation/pages/assistant_settings_page.dart) (pestaña de Privacidad), diálogo de PIN de desbloqueo/bloqueo y selector de estado.
      - Batería de 6 pruebas unitarias en [secure_vault_test.dart](file:///c:/Users/Hugo/ana_app/test/secure_vault_test.dart) pasando al 100%.

    - **Geolocalización Contextual y Detección de Zonas (§6, §22 del Roadmap)**:
      - Creación de [location_context_service.dart](file:///c:/Users/Hugo/ana_app/lib/core/services/location_context_service.dart) como `ChangeNotifier` con clasificación de zonas (`casa`, `oficina`, `supermercado`, `gimnasio`, `en tránsito`) y generación proactiva de recordatorios según la zona actual.
      - Componente [location_context_banner.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/widgets/location_context_banner.dart) integrado fluidamente en la cabecera de [home_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/home/presentation/pages/home_page.dart) con selector modal de zonas y badge interactivo.
      - Batería de 5 pruebas unitarias en [location_context_test.dart](file:///c:/Users/Hugo/ana_app/test/location_context_test.dart) pasando al 100%.

    - **Quick Capture Bridge**:
      - Conexión de `UserIntentType.organizeWeek` en [quick_capture_sheet.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/presentation/widgets/quick_capture_sheet.dart) hacia la ruta `/modo-agente`.

    - **Salud del Proyecto y Verificación Live en Emulador Pixel 8 (`emulator-5554`)**:
      - Verificación visual completa mediante ADB screenshots: captura de voz desglosada en Evento y Compra, cambio interactivo de zona geográfica y desbloqueo de Bóveda con PIN.
      - **92/92 pruebas unitarias pasando al 100%** en `flutter test` en 15 suites de pruebas.
      - **0 errores y 0 advertencias** en `flutter analyze`.

    - **Pulido Visual, Estados Vacíos Premium y Resiliencia en Modo Invitado**:
      - **Creación de [empty_state_view.dart](file:///c:/Users/Hugo/ana_app/lib/core/widgets/empty_state_view.dart)**: Componente con animación de entrada (fade & scale con curva bezier), halo de gradiente de color personalizado, tipografía moderna y botón de acción directa integrado en `TasksPage`, `ShoppingPage`, `NotesPage` y `ReminderListPage`.
      - **Unificación de Repositorios Core en Modo Demo**: Actualizados [task_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/tasks/data/repositories/task_repository_impl.dart), [note_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/notes/data/repositories/note_repository_impl.dart), [event_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/calendar/data/repositories/event_repository_impl.dart), [reminder_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/reminders/data/repositories/reminder_repository_impl.dart) y [finance_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/finances/data/repositories/finance_repository_impl.dart) para utilizar `_auth.currentUser?.uid ?? 'guest_user'`, garantizando persistencia y creación sin fallos silenciosos en modo invitado/offline.
      - **Ampliación de Comandos de Navegación en [assistant_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/presentation/pages/assistant_page.dart)**: Soporte completo por voz y texto para abrir Modo Agente, H.A.B.L.A., Plan My Day, Focus, Proyectos, Revisión Semanal y Automatizaciones con respuesta TTS, además de chips táctiles directos.
      - **Estado de Pruebas**: **92/92 tests pasando (100%)** y **0 errores, 0 advertencias** en `flutter analyze`.

    - **Batería de Pruebas Exhaustivas y Verificación Live en Emulador Pixel 8 (`emulator-5554`)**:
      - **Ampliación de Pruebas Automatizadas a 101/101 (100% Passing)**:
        - Creación de [empty_state_view_test.dart](file:///c:/Users/Hugo/ana_app/test/empty_state_view_test.dart): 3 pruebas de renderizado de icono/título/descripción, ejecución de callback del botón de acción y temas de color personalizados.
        - Creación de [advanced_intent_and_edgecases_test.dart](file:///c:/Users/Hugo/ana_app/test/advanced_intent_and_edgecases_test.dart): 6 pruebas de casos límite para el motor NLP de Ana (prefijos imperativos de notas como `apunta`, categorización de ingresos financieros, precisión horaria en eventos, robustez ante cadenas vacías y propuestas completas).
        - Mejora del motor NLP en [intent_parser_service.dart](file:///c:/Users/Hugo/ana_app/lib/features/assistant/data/services/intent_parser_service.dart) para soportar el imperativo `apunta` y la categoría de ingresos.
        - Ejecución total: `flutter test` ejecutó las 17 suites con **101 tests pasados con éxito (0 fallos)** en 8 segundos.
        - Calidad de código: `flutter analyze` completado con **0 errores y 0 advertencias** (`No issues found!`).
      - **Pruebas End-to-End Interactivas en el Emulador Pixel 8**:
        - **Flujo 1 (Captura Rápida & NLP Compuesto)**: Dictado/escritura de *"El jueves llevar cámara al taller y comprar batería"*; segmentación precisa en `📅 Evento` + `🛒 Compra` con propuesta visual.
        - **Flujo 2 (Gestión de Tareas y Reactividad en Dashboard)**:
          - Creación de tarea *"Repasar presentacion"*.
          - Actualización en tiempo real en la `HomePage`: la tarjeta `DailyBriefingCard` mostró la prioridad activa, el badge de `Progreso y actividad` se sincronizó instantáneamente.
          - Marcar como completada: la barra de progreso animó suavemente hasta el **100% (1 de 1 completadas)** con color azul completo.
          - Menú contextual y diálogo de confirmación: apertura de opciones (Editar/Eliminar), confirmación de borrado en Firestore y transición fluida al nuevo componente [EmptyStateView](file:///c:/Users/Hugo/ana_app/lib/core/widgets/empty_state_view.dart) ("*Todo al día*") con botón proactivo de creación.
          - Retorno a Home: la tarjeta de tareas se recalculó automáticamente a **0% (0 de 0 completadas)**.
        - **Flujo 3 (Recordatorios y Notificaciones Seguras)**:
          - Apertura de `Crear recordatorio` -> programación de recordatorio *"Tomar agua y caminar"*.
          - Verificación en la `HomePage`: los recordatorios programados aparecieron inmediatamente en la cabecera del dashboard con hora e icono de campana 🔔.
          - Diálogo de edición interactivo y opciones contextuales verificadas en la lista.
        - **Flujo 4 (Finanzas y Balance Dinámico)**:
          - Apertura del módulo `Finanzas` -> formulario de nuevo movimiento.
          - Selección de categoría `🛒 Alimentación`, importe `24.50 €` y concepto `Supermercado`.
          - Persistencia en Firestore y retorno al dashboard: la tarjeta `Balance mensual` en la `HomePage` se actualizó reactivamente mostrando `-49.00 €` con badge rojo de decremento monetario (`↓ -49.00 €`).
        - **Flujo 5 (Focus Mode & Pomodoro)**:
          - Navegación a `/focus` -> inicio de sesión de 25 minutos con animación de avance en carretera (`FocusProgressRoad`), cambio dinámico de botones a Pausar/Reiniciar y retorno seguro.
        - **Flujo 6 (H.A.B.L.A. & Asistente Emocional)**:
          - Apertura de `H.A.B.L.A.`, selector de ánimo y envío de mensaje: *"Me siento muy productivo y tranquilo hoy"*.
          - Recepción de respuesta empática en burbuja de chat con botón de locución TTS y sugerencias de acciones rápidas (`Guardar en Diario`, `Organizar`, `Focus 25m`).
        - **Flujo 7 (Corrección de Aserciones DropdownButton en Toda la App)**:
          - Identificación y corrección del error `items.where((item) => item.value == value).length == 1` que causaba pantalla roja en Flutter debug cuando un elemento contenía una categoría no predeterminada o valor no listado.
          - Blindaje dinámico aplicado en `ShoppingPage`, `PurchaseStatsPage`, `FinanceStatsPage` y `AssistantSettingsPage`.
        - **Flujo 8 (Puente Compras-Finanzas Verificado 100% en Vivo)**:
          - Edición de artículo con precio asignado (29.50 €).
          - Checkbox de compra completada activa el modal contextual *"Sugerencia de Ana (Finanzas)"* con categoría sugerida *Electrónica*.
          - Confirmación y registro automático de la transacción en Finanzas.
          - Actualización en tiempo real del balance mensual en el Dashboard (de -68.80 € a -98.30 €) sin polling ni recargas.
          - Visualización y verificación de gráficos de barras y donut en `FinanceStatsPage`, y exportación mensual a CSV funcional.
        - **Flujo 9 (Captura Rápida Multimodal & Calendario Anual Verificados en Vivo)**:
          - Confirmación en el modal "Cuéntaselo a Ana" de peticiones compuestas: el evento se guardó en `events` y el artículo en `shopping`.
          - Navegación al Calendario: jueves 8 de octubre muestra los puntos de eventos activos y al seleccionarlo despliega la tarjeta *"Llevar cámara al taller - Agendado: 08/10 a las 09:00"*.
          - Vista Anual (`CalendarYearPage`): cuadrícula interactiva de 12 meses (ENE-DIC) con marcas de eventos y navegación focalizada por mes.
        - **Flujo 10 (H.A.B.L.A. & Diario Emocional Verificados en Vivo)**:
          - Check-in reactivo de estado de ánimo: selección de `😐 Neutral` con resaltado visual inmediato y persistencia de sesión.
          - Conversación empática con síntesis de voz: envío de reflexión y recepción de respuesta empática con burbujas de mensaje y botón TTS.
          - Generación automática de borrador de Diario: pulsación de *"Guardar Diario"* con estructuración automática en 4 preguntas de introspección (*"¿Cómo me he sentido?"*, *"¿Qué me ha afectado o preocupado?"*, etc.).
          - Persistencia tolerante a offline: adición de timeout seguro de 2s en [habla_repository_impl.dart](file:///c:/Users/Hugo/ana_app/lib/features/habla/data/repositories/habla_repository_impl.dart) para evitar bloqueos del hilo UI en modo offline o emulador.
          - Verificación visual en [habla_journal_page.dart](file:///c:/Users/Hugo/ana_app/lib/features/habla/presentation/pages/habla_journal_page.dart) (`/habla-diario`): listado ordenado de entradas reflexivas con emojis, marcas temporales y botones de edición y borrado.
        - **Flujo 11 (Modo Focus con Pomodoro y Animación de Carretera en Vivo)**:
          - Puente directo desde H.A.B.L.A. mediante el botón contextual `[⏱ Focus (25m)]`: carga automática del objetivo actual (*"H has sido un dia in"*).
          - Inicio y cuenta atrás reactiva (25 min, enfoque profundo, arco de progreso circular).
          - Trayecto animado del coche en `FocusProgressRoad` con avance porcentual e indicador de puntos acumulados.
          - Control interactivo: prueba de botón de pausa (`⏸ Pausar` -> `▶ Reanudar`) y reinicio limpio (`⏹ Reiniciar` -> `25:00`).
        - **Flujo 12 (Plan My Day & Smart Scheduling en Vivo)**:
          - Navegación a `/plan-my-day`: carga de propuesta horaria estructurada mediante chips de sugerencia rápida.
          - Soporte de planificación nocturna en [generate_day_plan_usecase.dart](file:///c:/Users/Hugo/ana_app/lib/features/plan_my_day/domain/usecases/generate_day_plan_usecase.dart): si la hora es tardía (>= 21h), planifica automáticamente la mañana siguiente a las 09:00 evitando bucles vacíos.
          - Timeline visual en `DayScheduleTimeline`: nodos interactivos, bloques de trabajo y descansos con insignias de tipo (`Bloque`, `Descanso`).
          - Fijación en calendario con feedback SnackBar instantáneo y puente directo a `Modo Focus` con preselección del primer bloque (*"Avanzar objetivo principal"*).
        - **Flujo 13 (Revisión Semanal & Tareas Estancadas en Vivo)**:
          - Apertura de `/revision-semanal`: cálculo reactivo de las fechas de la semana actual (5 oct - 11 oct).
          - 6 tarjetas métricas consolidadas (Tareas completadas, Compras realizadas, Gastos semanales, Proyectos activos, Tiempo en Focus, Espacio Bienestar H.A.B.L.A.).
          - Auditoría de tareas estancadas con mensaje respetuoso y amigable (*"¡Todo al día! No tienes tareas estancadas esta semana"*).
          - Locución por síntesis de voz TTS del resumen semanal mediante el botón de altavoz superior.
      - **Estado Final de Pruebas y Salud del Código**:
        - `flutter test`: **101/101 pruebas unitarias pasando (100%)**.
        - `flutter analyze`: **0 errores, 0 advertencias** (`No issues found!`).


---

## 📅 Sesión: Octubre 2026 (28 oct) — H.A.B.L.A. Avanzado: QA Final

### Contexto
Continuación de la implementación de H.A.B.L.A. avanzado (§12 Directorio de Ayuda Profesional + §15 Insights Emocionales). Se implementaron en sesión anterior; esta sesión se dedicó íntegramente al QA y corrección de errores detectados por `flutter analyze`.

### Errores corregidos

#### 1. Import roto en `professional_resources_service.dart`
- **Causa**: `import '../entities/...'` incorrecto para archivo en `data/services/`
- **Fix**: Corregido a `'../../domain/entities/professional_resource.dart'`
- **Impacto**: Eliminó ~50 errores en cascada (tipo `ProfessionalResource` desconocido)

#### 2. Campo inexistente `EmotionalObservation.type`
- **Causa**: `emotional_insights_service.dart:73` usaba `obs.type` pero la entidad define `descriptor`
- **Fix**: `obs.type` → `obs.descriptor`

#### 3. `withOpacity()` deprecated (34+ warnings)
- **Archivos**: `emotional_insights_page.dart`, `professional_help_page.dart`
- **Fix**: Reemplazo global vía regex PowerShell → `.withValues(alpha: X)`

#### 4. Directiva `library` innecesaria + `dangling_library_doc_comments`
- **Fix**: Eliminada directiva `library`, cambiados `///` a `//` en comentarios de cabecera

#### 5. Import no usado `emotional_observation.dart` en insights service
- **Fix**: Eliminado (accesible transitivamente via `TalkSession`)

#### 6. Test `habla_advanced_features_test.dart` — constructor incorrecto y accesos nulos
- **Fix**: `EmotionalObservation(descriptor:, snippet:)`, `_buildSessions` → `buildSessions`, guarda nula en `results.first`

### Integración UI completada
- Botones AppBar en `HablaPage`: `📊 Tendencias`, `❤️ Ayuda Profesional` (además del ya existente `📖 Diario`)
- `EmotionalSafetyBanner`: botón "Ver más recursos de ayuda" → `ProfessionalHelpPage`
- `url_launcher 6.3.3` añadido como dependencia

### Estado Final
- `flutter analyze`: **0 errores, 0 warnings** (`No issues found!`)
- `flutter test`: **121/121 tests pasando (100%)** ✅

---

## 📅 Sesión: Noviembre 2026 — Pulido H.A.B.L.A. (Apt. 1) + Conectores Reales (Opción 3)

### 1. Pulido Completo de H.A.B.L.A. (Apartado 1 del Roadmap)
- **NLP Enriquecido (`HablaNlpService`)**:
  - Detección expandida a 8 categorías emocionales descriptivas (§7 spec): *saturación/agobio, preocupación, cansancio/agotamiento, frustración/enfado, tristeza, confusión/bloqueo, incertidumbre, ilusión/motivación*.
  - Filtro estricto de seguridad emocional (§11 spec): detección ampliada de riesgo (autolesión, suicidio, violencia, peligro inmediato y abuso) con números 024, 717 003 717 y 112.
  - Regla médica inviolable: ningún término de diagnóstico clínico, patología o medicación.
- **Reflexión Progresiva (§5 spec)**:
  - Preguntas socráticas secuenciales en modo `reflexionar` (*"¿Qué te pesa más?"* ➔ *"¿Depende de ti o de otros?"* ➔ *"¿Qué pequeño paso podrías dar?"*).
- **Panel de Confirmación "¿Lo he entendido bien?" (§4 spec)**:
  - En modos `ordenar` y `accion`, Ana presenta el resumen estructurado y botones interactivos `[Sí, es eso]` / `[Quiero corregir]`.
- **Puente HABLA ➔ Productividad (§6 y §17 spec)**:
  - Banner dinámico cuando Ana detecta tareas, compras o citas prácticas en la conversación.
  - Botón `[Organizar en Ana]` que prellena `QuickCaptureSheet` con confirmación explícita del usuario, o `[No ahora]`.
- **Privacidad y Borrado Completo (§9 y §10 spec)**:
  - Menú popup en AppBar con doble confirmación para borrar permanentemente todo el historial de sesiones y diario de H.A.B.L.A.

### 2. Conectores Reales (§24 del Roadmap — Opción 3)
- **Google Calendar Real (`GoogleCalendarService`)**:
  - Comunicación con API v3 oficial (`googleapis.com/calendar/v3`).
  - Soporte de Bearer Token OAuth2, almacenamiento seguro local, obtención y creación de eventos RFC 3339.
  - Sincronización reactiva con `IntegrationsNotifier` y UI con estado de sync.
- **Notion Real (`NotionIntegrationService`)**:
  - Conexión oficial a API v1 Notion (`api.notion.com/v1`) con versión `2022-06-28`.
  - Exportación de notas (bloques `paragraph`), tareas (bloques `to_do`) y proyectos estructurados (encabezados `heading_2` + listas de viñetas).
  - Búsqueda de bases de datos accesibles en el workspace del usuario.
- **Integración UI en `IntegrationsPage`**:
  - Diálogos para configurar tokens de Google Calendar y Notion.
  - Vistas previas de eventos sincronizados y accesos rápidos a configuración.

### 3. Salud del Código y Tests
- `dart analyze` / `flutter analyze`: **0 errores, 0 advertencias** (`No issues found!`).
- `flutter test`: **152/152 tests pasando al 100%**.

---

## 📅 Sesión: Noviembre 2026 — Ecosistema Notion Completo (3 Opciones) + UI + Aplazamiento de Calendar

### 1. Petición y Directrices del Usuario
- **Aplazamiento**: Dejar para lo último la conexión de Calendar y Google Calendar.
- **Ecosistema Notion en 3 Vertientes**:
  1. **Nuestro Propio Notion**: Espacio de trabajo nativo modular por bloques (párrafo, encabezados H1/H2/H3, to-dos interactivos, viñetas, numeradas, callouts destacados, citas y divisores), iconos emoji, portadas y subpáginas.
  2. **Conectar Notion**: Integración con API v1 de Notion (`api.notion.com/v1`) con token seguro y exportación remota de páginas.
  3. **Importar Notion**: Asistente de importación con previsualización para archivos Markdown (`.md`), CSV (`.csv`) y portapapeles.
- **Manos a la obra con la UI**: Interfaz visual completa, responsiva e interactiva.
- **Actualizar plan primero**: Plan documentado en artifact `plan_notion_ecosystem.md`.

### 2. Implementación de Arquitectura (`lib/features/notion_workspace/`)
- **Dominio**:
  - `NotionBlock`, `NotionBlockType` (con metadata de iconos y etiquetas legibles).
  - `NotionPage` (título, emoji, color de banner, lista de bloques, fechas y jerarquía).
  - `NotionImportResult` (páginas parseadas, bloques totales, advertencias e información de origen).
  - `NotionWorkspaceRepository` (contrato reactivo para páginas, bloques, checks to-do e importación).
- **Datos**:
  - `NotionBlockModel` y `NotionPageModel` con serialización segura y tolerante a nulos para Firestore y memoria reactiva local.
  - `NotionImporterService`: Parser inteligente para Markdown (títulos `#`, checkboxes `- [ ]`, viñetas `-`, quotes `>`, divisores `---`, callouts `💡`) y tablas CSV de Notion (convertidas en bloques de propiedades y valores estructurados).
  - `NotionWorkspaceRepositoryImpl`: Soporte offline-first / modo invitado reactivo con `StreamController.broadcast` y sincronización con subcolección `users/{uid}/notion_pages`.
- **Presentación (UI y Estado)**:
  - `NotionWorkspaceNotifier`: Gestión de páginas, creación optimista con plantillas predefinidas (Sprint Backlog, Notas de Reunión, etc.), edición de bloques, toggle instantáneo de checks y exportación remota hacia la API de Notion.
  - `NotionHubPage`: Pantalla principal con switch/tabs animadas:
    - Tab 1: **🌱 Mi Espacio**: Grid de páginas interactivas, botón flotante `[+ Nueva Página]`, selector de plantillas, contador de bloques y acciones de exportar/eliminar.
    - Tab 2: **🔌 Conectar Notion**: Tarjeta de estado de conexión API oficial, selector de páginas locales para exportar directamente y feedback en tiempo real.
    - Tab 3: **📥 Importar Notion**: Acceso rápido al asistente de importación para Markdown y CSV.
  - `NotionPageEditorPage`: Editor por bloques interactivo con selección de emoji, portada de color, barra inferior de inserción rápida (`[+ Bloque] [☑ Tarea] [• Viñeta] [H2] [💡 Destacado] [--- Divisor]`) y menú modal "/" (`BlockTypePickerSheet`).
  - `NotionImportWizardPage`: Asistente interactivo con selector de formato (Markdown / CSV), área de texto con pegado directo, botón para cargar ejemplo de Notion, previsualización en vivo de bloques y confirmación explícita antes de guardar.
- **Integración Global**:
  - `lib/main.dart`: Registro de `NotionWorkspaceNotifier` en `MultiProvider` y ruta `'/notion'` registrada.
  - `lib/features/home/presentation/pages/home_page.dart`: Añadido al Drawer lateral y al menú popup de navegación rápida.

### 3. Salud del Código y Verificación
- `dart analyze` / `flutter analyze`: **0 errores, 0 advertencias** (`No issues found!`).
- `test/notion_workspace_feature_test.dart`: 9/9 tests pasando al 100%.
- Suite completa (`flutter test`): **161/161 tests pasando al 100%** (0 fallos).

---

## 📅 Sesión: Noviembre 2026 — Pulido de Notion, Clima Real Open-Meteo (§22), Noticias Categorizadas (§21) y Geofencing Interactivo (§23)

### 1. Mejoras y Optimización en Notion
- **Reordenamiento y duplicación de bloques**: Opciones táctiles `[Mover arriba]`, `[Mover abajo]` y `[Duplicar bloque]` en el menú de cada bloque.
- **Debounced Auto-Save (350ms)** en `NotionPageEditorPage`: persistencia fluida sin lag ni parpadeos de cursor.
- **Exportación a Markdown (.md) al portapapeles**: nuevo botón en AppBar para copiar toda la estructura de la página en Markdown nativo.
- **Selector de Plantillas** en `NotionHubPage`: modal inferior con plantillas predefinidas (*Página en Blanco*, *Sprint / Proyecto*, *Minuta de Reunión*, *Brainstorming / Ideas*).
- **Reactividad del TabController**: sincronización inmediata del FAB al deslizar pestañas.

### 2. Clima Contextual Real con Open-Meteo (§22)
- `WeatherIntegrationService`: Integración con API abierta y libre de Open-Meteo (`api.open-meteo.com` y `geocoding-api.open-meteo.com`).
- Coordenadas pre-calculadas para las principales ciudades (Madrid, Barcelona, Valencia, Sevilla, Bilbao, Zaragoza, etc.) y geocodificación automática para cualquier otro municipio.
- Mapeo de códigos meteorológicos WMO a texto descriptivo y emojis (☀️, ⛅, 🌧️, ❄️, ⛈️).
- Alertas de lluvia dinámicas según probabilidad horaria y fallback local determinista ante caídas de red o modo avión.
- Diálogo en `IntegrationsPage` para cambiar la ciudad meteorológica activa.

### 3. Noticias y Briefing Matutino (§21)
- `NewsIntegrationService`: Curaduría categorizada en 4 pilares: *IA & Tecnología*, *Economía & Mercados*, *Productividad*, *España & Europa*.
- `NewsBriefingSheet`: Chips de filtrado interactivo por categoría y botones de acción rápida en cada noticia para **[Guardar en Notas]** (`NotesNotifier`) o **[Añadir a Tareas]** (`TaskNotifier`).

### 4. Geolocalización Activa y Micro-Acciones en Dashboard (§23)
- `LocationContextBanner`:
  - En zona *Supermercado*: muestra un checklist interactivo directo con los primeros artículos pendientes de la lista de compras para marcarlos comprados desde el Dashboard sin tener que abrir la pantalla de compras.
  - En zona *Oficina/Trabajo*: acceso directo a lanzar Modo Focus.
  - En zona *Casa*: acceso directo al check-in emocional con H.A.B.L.A.

### 5. Verificación
- `dart analyze`: **0 errores, 0 advertencias** (`No issues found!`).
- `flutter test`: **161/161 tests pasando al 100%**.

---

## 📅 Sesión: Noviembre 2026 — Preparación de Producción, Assets de Release y Compilación Android (Opción 2)

### 1. Identidad de Marca y Nombre de la Aplicación
- `AndroidManifest.xml`: Nombre de la aplicación cambiado de `"ana_app"` al nombre oficial `"Ana"`.
- `pubspec.yaml`: Descripción actualizada a `"Ana — Asistente personal contextual, inteligente y privado."`.

### 2. Iconos Adaptativos Nativos (Android 8.0+)
- Creado directorio `android/app/src/main/res/mipmap-anydpi-v26/` con `ic_launcher.xml` y `ic_launcher_round.xml`.
- Vector de primer plano `ic_launcher_foreground.xml`: monograma geométrico estilizado "A" en blanco con destello contextual cian (`✦`).
- Paletas de colores definidas en `values/colors.xml` y `values-night/colors.xml`.

### 3. Splash Screen Nativo (Light & Dark)
- Creado vector de identidad visual `ic_ana_logo.xml` (badge circular índigo con monograma "A" y destello).
- Actualizados `drawable/launch_background.xml` y `drawable-v21/launch_background.xml` para centrar el isotipo con fondo adaptativo (`splash_bg`) eliminando la pantalla en blanco al iniciar.

### 4. Resolución de Dependencias y Compilación Nativa
- Solucionada incompatibilidad de AAR metadata de `androidx.core` y `androidx.browser` mediante `resolutionStrategy` en `build.gradle.kts`.
- Configurado `proguard-rules.pro` para optimización de release.
- Verificación de compilación nativa exitosa: `√ Built build\app\outputs\flutter-apk\app-debug.apk` con código de salida 0.
- `dart analyze`: **0 errores, 0 advertencias** (`No issues found!`).

---

## 📅 Sesión: Noviembre 2026 — Reincorporación Completa de Reconocimiento de Voz Nativo (Speech-to-Text)

### 1. Contexto y Diagnóstico
- `speech_to_text` fue temporalmente retirado en el commit `cf999be` debido a fallos de inicialización en Android 11+ (API 30+) causados por restricciones de visibilidad de paquetes del sistema operativo.
- Diagnóstico: Android requiere permisos explícitos de micrófono/bluetooth y una declaración en `<queries>` en `AndroidManifest.xml` para que el sistema reconozca `android.speech.RecognitionService`.

### 2. Configuración Nativa y Permisos
- **Android (`AndroidManifest.xml`)**:
  - Permisos añadidos: `RECORD_AUDIO`, `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_CONNECT`.
  - Sección `<queries>` configurada con `<intent><action android:name="android.speech.RecognitionService"/></intent>`.
- **iOS (`Info.plist`)**:
  - Añadidas claves `NSMicrophoneUsageDescription` y `NSSpeechRecognitionUsageDescription` con textos descriptivos transparentes en español.
- **Dependencias (`pubspec.yaml`)**:
  - Activado `speech_to_text: ^6.6.2` y resuelto limpiamente con `flutter pub get`.

### 3. Arquitectura y Capas Implementadas
- **Servicio Core (`lib/core/services/voice_recognition_service.dart`)**:
  - Encapsula `SpeechToText` con inicialización tolerante a fallos, soporte automático para locales en español (`es_ES`), detección de disponibilidad y callbacks `onStatus` y `onError`.
  - Opciones modernas `SpeechListenOptions(cancelOnError: true, partialResults: true)` sin métodos deprecados.
  - Inyección en `MultiProvider` en `lib/main.dart` con ciclo de vida seguro (`cancelListening` en dispose).
- **Asistente Principal (`lib/features/assistant/presentation/pages/assistant_page.dart`)**:
  - Reemplazado el mock por `VoiceRecognitionService` real. Soporta tanto modo Push-to-Talk (mantener pulsado) como Tap-to-Talk (pulsar para hablar) con streaming de transcripción en tiempo real y disparo automático de comandos al finalizar.
- **Quick Capture Modal ("Cuéntaselo a Ana" - `quick_capture_sheet.dart`)**:
  - Incorporado botón interactivo de micrófono en el campo de texto. Permite dictar notas, tareas, eventos o compras con transcripción en vivo en el campo de texto y confirmación visual antes de enviar.
- **Acompañamiento Emocional (`lib/features/habla/presentation/pages/habla_page.dart`)**:
  - Incorporado botón de micrófono en la barra de entrada de mensajes. Permite desahogarse y hablar libremente con Ana manos libres; la transcripción en vivo llena el campo de texto con feedback visual en tonos verde azulado (`teal`).

### 4. Calidad, Pruebas y Verificación
- **Nuevas pruebas unitarias (`test/core/services/voice_recognition_service_test.dart`)**:
  - Verificación de estado inicial seguro, tolerancia en entornos sin hardware nativo y llamadas seguras a `stop` y `cancel`.
- **Análisis estático (`dart analyze`)**: **0 errores, 0 advertencias, 0 lints** (`No issues found!`).
- **Suite de pruebas unitarias (`flutter test`)**: **165/165 tests pasando al 100%** (161 anteriores + 4 nuevos).

---

## 📅 Sesión: Diciembre 2026 — Bóveda real, noticias RSS y reglas Firestore

- La bóveda anterior era XOR con clave débil y no persistía el PIN. Ahora `SecureVaultService` usa AES-256-GCM + PBKDF2 (paquete `cryptography`), formato `ENC2::`, PIN mínimo 6.
- Diario Emocional: `JournalCipher` cifra felt/affected/understood/nextSteps si hay PIN. Bloqueada: no se guarda ni se edita. Entradas antiguas siguen en claro hasta editarlas.
- Sin cifrar todavía: `habla_sessions` (mensajes del chat), notas y finanzas.
- Noticias: RSS reales (Xataka, Expansión, Genbeta, EL PAÍS), sin titulares inventados si no hay red.
- `firestore.rules`: subcolecciones `users/{uid}/**` permitidas y `update` no puede cambiar `userId`. **Pendiente desplegar.**
- Pendiente: i18n (`AppStrings` sin usar), accesibilidad, GPS real, automatizaciones en segundo plano, firma release, calendarios (al final).
- Android no compilaba (`speech_to_text` 6.6.2 usaba la API `Registrar`). Subido a speech_to_text 7.4.0 y Firebase mayor (core 3, auth 5, firestore 5, storage 12). APK debug compila; 176 tests, analyze limpio.
- Compilar con Java 21 (JBR de Android Studio): `flutter build` toma Java 25 y Gradle 8.10.2 falla.
