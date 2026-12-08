# ANA — PRODUCT EVOLUTION ROADMAP 2026+
## Documento maestro para Antigravity

> Ejecutar DESPUÉS de terminar el trabajo actualmente en curso.
> No interrumpir ni rehacer trabajo existente sin auditarlo primero.

# 0. OBJETIVO

Evolucionar Ana desde una aplicación modular de tareas/notas/calendario/compras/finanzas hacia un **asistente personal contextual**.

Visión:
> **Tú hablas → Ana entiende → Ana organiza → tú confirmas → Ana actúa.**

Debe seguir siendo:
- sencilla
- rápida
- bonita
- privada
- fiable
- útil sin IA
- asistida por IA cuando aporta valor
- controlada por el usuario

La IA no debe convertirse en el centro visual.

# 1. REGLAS PARA ANTIGRAVITY

Antes de implementar:
1. leer este documento
2. leer `ANA_Antigravity_Project_Guide.md`
3. auditar repositorio real
4. comprobar qué partes del roadmap original ya están hechas
5. comparar implementación vs arquitectura objetivo
6. crear informe de diferencias
7. proponer orden
8. solo pedir confirmación para decisiones destructivas/ambiguas

No duplicar funcionalidades.

# 2. FILOSOFÍA

Ana debe destacar por:
- **Contexto:** entender relaciones entre cosas.
- **Fricción:** reducir pasos.
- **Acción:** convertir lenguaje natural en acciones.
- **Control:** confirmar acciones sensibles.
- **Memoria:** recordar lo útil con consentimiento.
- **Simplicidad:** interfaz limpia.

# 3. MAPA DE PRODUCTO

```text
ANA
├── Today
├── Tasks
├── Calendar
├── Notes
├── Shopping
├── Finance
├── Projects
├── HABLA
├── Focus
├── Assistant
└── Search / Capture
```

No convertir todo en pestañas principales. El dashboard debe mostrar contexto.

# 4. QUICK CAPTURE

Entrada universal desde cualquier pantalla:
- Tarea
- Nota
- Evento
- Compra
- Recordatorio
- Voz
- H.A.B.L.A.

Principal:
**🎙️ Cuéntaselo a Ana**

Ejemplo:
> "El jueves tengo que llevar la cámara al taller y comprar una batería."

Propuesta:
```text
☑ Llevar cámara al taller — jueves
☑ Comprar batería

[Añadir todo] [Editar]
```

# 5. NATURAL LANGUAGE / INTENT ENGINE

Arquitectura:
```text
Natural Language
 ↓
Intent Parser
 ↓
Entities
 ↓
Action Proposal
 ↓
User Confirmation
 ↓
Repository / Service
```

Intenciones iniciales:
- create_task
- create_note
- create_event
- create_reminder
- create_shopping_item
- create_finance_entry
- search
- summarize
- plan_day
- daily_briefing

No ejecutar acciones destructivas sin confirmación.

# 6. VOICE ASSISTANT

Priorizarlo.

```text
Voice
 ↓
Speech-to-text
 ↓
Intent detection
 ↓
Action
 ↓
TTS confirmation
```

Ejemplos:
- "Recuérdame llamar al dentista mañana a las ocho."
- "Añade leche a la compra."
- "¿Qué tengo hoy?"
- "Planifica mi tarde."

# 7. DAILY BRIEFING

Crear:
**Buenos días**

Mostrar solo lo relevante:
- eventos
- tareas
- recordatorios
- compras
- finanzas
- proyectos
- Focus
- noticias opcionales

Ejemplo:
```text
Buenos días.

Hoy tienes:
10:00 Clase
14:00 Evento
3 tareas
2 recordatorios

Lo más importante:
Terminar proyecto X

¿Quieres que organice tu día?
```

# 8. PLAN MY DAY

Entrada:
> "Tengo que estudiar, hacer la compra, entrenar y terminar el proyecto."

Generar propuesta:
```text
09:30 — Proyecto
11:00 — Descanso
11:20 — Estudio
13:00 — Compra
18:00 — Entrenamiento
```

Debe ser propuesta. No modificar calendario automáticamente.

# 9. SMART SCHEDULING

Factores:
- duración
- deadlines
- eventos existentes
- preferencias
- prioridad
- descansos
- ubicación si está autorizada

Resultado:
> "Te propongo mover X a las 18:30."

No:
> "He movido X."

# 10. PROJECTS

Crear concepto:
```text
Project
├── Tasks
├── Notes
├── Events
├── Shopping
├── Finance
├── Files
└── Progress
```

Ejemplo: Proyecto Viaje con tareas, notas, calendario, compras y gastos.

Diseñar relaciones sin romper colecciones existentes.

# 11. CONTEXT ENGINE

Crear una capa de contexto:
```text
ContextEngine
```

Responsabilidades:
- recuperar contexto relevante
- relacionar entidades
- construir contexto para IA
- respetar permisos
- respetar memoria
- minimizar datos enviados a modelos

Ejemplo:
> "¿Cómo va el viaje?"

Debe poder encontrar proyecto, tareas, eventos, notas, gastos y compras relacionados.

# 12. GLOBAL SEARCH

Buscar en:
- tareas
- notas
- eventos
- compras
- finanzas
- proyectos
- conversaciones autorizadas

Ejemplo:
> "tarjeta SD"

Resultados agrupados por módulo.

# 13. MEMORY

Separar:
### App Memory
Preferencias y datos funcionales.

### Assistant Memory
Contexto útil autorizado.

### H.A.B.L.A. Memory
Información emocional/sensible.

La tercera necesita controles reforzados.

# 14. WEEKLY REVIEW

```text
Tu semana

32 tareas completadas
7 pendientes
14 compras
327 € gastados
3 proyectos activos
```

Después:
> "Has mantenido pendiente esta tarea durante dos semanas."

Opciones:
**[Reprogramar] [Eliminar] [Ignorar]**

No juzgar.

# 15. FINANCE + SHOPPING

Conectar módulos.

Ejemplo:
> Monitor — 249 €

Puede proponer:
**Finance → Electrónica → 249 €**

Solo con consentimiento y reglas claras.

# 16. H.A.B.L.A.

Implementar como feature independiente.

Leer y seguir `HABLA_Feature_Spec.md`.

Concepto:
> **Habla. Suéltalo todo. Ana te ayuda a ponerlo en orden.**

Funciones:
- desahogo
- voz
- texto
- resumen
- reflexión
- observaciones descriptivas
- recomendaciones generales
- acciones prácticas opcionales
- diario
- memoria
- seguridad emocional

Nunca diagnosticar ni presentarse como psicólogo.

# 17. H.A.B.L.A. → PRODUCTIVIDAD

Ejemplo:
> "Estoy agobiado porque tengo tres trabajos, tengo que comprar material y mañana tengo una reunión."

Propuesta:
```text
📚 3 trabajos
🛒 material
📅 reunión mañana

¿Quieres que lo organice en Ana?
```

Opcional.

# 18. H.A.B.L.A. → FOCUS

Después de ganar claridad:
> "¿Quieres hacer 25 minutos para empezar por el trabajo más urgente?"

**[Empezar Focus]**

Flujo:
```text
Emoción → Claridad → Acción → Focus
```

# 19. FOCUS MODE

Mantener la idea original del coche:
- sesión
- temporizador
- puntos
- progreso
- rachas opcionales
- resumen

No sobre-gamificar.

# 20. DASHBOARD

Convertirlo en **Today**, no catálogo de módulos.

Orden orientativo:
1. saludo/estado
2. agenda inmediata
3. tarea importante
4. Quick Capture
5. progreso
6. finance/shopping resumidos
7. proyectos
8. briefing
9. Focus

Personalizar después.

# 21. NEWS

Briefing opcional:
- tecnología
- IA
- mercados
- España
- intereses

Formato:
> "3 cosas importantes para ti."

No llenar el dashboard.

# 22. WEATHER

Contexto opcional:
> "Mañana tienes una sesión exterior. Hay previsión de lluvia."

Solo si el usuario ha autorizado ubicación y existe una relación clara con el contexto.

# 23. MAPS / LOCATION

Futuro:
- eventos
- desplazamientos
- ubicaciones de tareas
- recordatorios basados en ubicación

Siempre con permiso explícito.

# 24. INTEGRACIONES

Roadmap:
### Calendario
Google Calendar / Apple Calendar / Outlook

### Productividad
Todoist / Notion / Google Tasks

### Comunicación
Gmail / Telegram / WhatsApp cuando sea técnicamente viable

### Información
Weather / News / Maps

Arquitectura:
```text
Integration
├── GoogleCalendar
├── AppleCalendar
├── Gmail
├── Weather
└── ...
```

No acoplar features directamente a proveedores.

# 25. AUTOMATIONS

Fase avanzada:
> "Todos los domingos a las 20:00 hazme el resumen."

> "Si tengo una reunión mañana, recuérdame preparar el material."

Arquitectura:
```text
Trigger
 ↓
Condition
 ↓
Proposed Action
 ↓
Permission
 ↓
Execution
 ↓
Log
```

Toda automatización visible y revocable.

# 26. AGENT MODE

Solo cuando lo anterior sea estable.

Ejemplo:
> "Ana, organiza mi semana."

Proceso:
1. analiza calendario
2. analiza tareas
3. analiza proyectos
4. detecta conflictos
5. propone cambios
6. muestra resumen
7. pide confirmación
8. ejecuta
9. registra cambios

Nunca acceso ilimitado por defecto.

# 27. DESIGN SYSTEM

Mantener:
### Light
blanco + azul pastel + gris suave

### Dark
gris oscuro + azul profundo + blanco

Características:
- espacio
- tipografía clara
- bordes suaves
- microanimaciones
- iconografía coherente
- sin exceso de tarjetas
- sin "AI glow" permanente

# 28. PRIVACY

Diseñar con:
- least privilege
- minimización
- consentimiento
- separación de datos sensibles
- logs controlados
- borrado
- exportación
- cifrado cuando corresponda
- configuración por integración

Especial atención a:
H.A.B.L.A. / Finance / Location / Calendar / Voice / Memory

# 29. SECURITY

Auditar:
- Firebase Auth
- Firestore rules
- Storage rules
- validación server-side
- ownership
- acceso entre usuarios
- datos sensibles
- API keys
- secrets
- logs

Nunca confiar solo en validaciones de Flutter.

# 30. OFFLINE-FIRST

Prioridad:
1. lectura local
2. creación local
3. cola de sincronización
4. resolución de conflictos
5. sincronización Firebase

Especialmente:
Tasks / Notes / Shopping / Calendar / Finance

# 31. TESTING

### Unit
Use cases, parsers, repositories

### Widget
pantallas y formularios

### Integration
Firebase, sync, notifications

### AI / Intent
Ejemplo:
Input:
> "mañana a las 8 llámame para llamar al dentista"

Expected:
```text
create_reminder
date = tomorrow
time = 08:00
title = llamar al dentista
```

Crear batería amplia de frases ambiguas.

# 32. OBSERVABILITY

Sin invadir privacidad:
- errores
- fallos de sync
- tiempos
- crashes

No registrar contenido sensible innecesariamente.

# 33. PERFORMANCE

Objetivos:
- arranque rápido
- scroll fluido
- consultas eficientes
- reconstrucciones mínimas
- imágenes optimizadas
- caché
- paginación cuando corresponda

# 34. ACCESSIBILITY

Revisar:
- texto
- contraste
- lectores de pantalla
- targets táctiles
- navegación
- feedback de voz
- reducción de animaciones

# 35. INTERNACIONALIZACIÓN

Preparar:
- español
- inglés

No hardcodear textos.

# 36. ROADMAP FINAL

## FASE A — terminar trabajo actual
No tocar salvo bugs críticos.

## FASE B — auditoría
Arquitectura / Firebase / features / tests / dependencias / UX

## FASE C — estabilización
Shopping / Tasks / Notes / Calendar / Reminders / Finance

## FASE D — Core Assistant
Quick Capture / Natural Language / Voice / Intent system

## FASE E — Dashboard
Today / Briefing / Progress / Search

## FASE F — Projects + Context
Projects / relationships / ContextEngine / Global Search

## FASE G — H.A.B.L.A.
MVP / voz / resumen / reflexión / memoria / seguridad

## FASE H — Planning
Plan My Day / Weekly Review / Smart Scheduling

## FASE I — Focus
Focus / XP / sessions

## FASE J — Integrations
Google / Apple / Outlook / Gmail / Weather / News / Maps

## FASE K — Offline
cache / sync / conflicts

## FASE L — Automation
triggers / conditions / actions

## FASE M — Agent
agent mode / permission system / audit log

## FASE N — Release
testing / privacy / security / performance / Android / iOS / stores

# 37. CRITERIO DE ACEPTACIÓN

Una feature no está terminada porque "funciona".

Debe ser:
```text
Correcta
+
Bonita
+
Rápida
+
Testeada
+
Segura
+
Integrada
+
Accesible
+
Mantenible
```

# 38. MÉTODO DE TRABAJO

Para cada feature:
```text
AUDIT
 ↓
DESIGN
 ↓
MODEL
 ↓
USE CASES
 ↓
REPOSITORY
 ↓
STATE MANAGEMENT
 ↓
UI
 ↓
INTEGRATION
 ↓
TESTS
 ↓
ANALYZE
 ↓
FORMAT
 ↓
MANUAL QA
 ↓
DOCUMENT
```

No implementar una feature grande directamente dentro de una pantalla.

# 39. NO REGRESIÓN

Antes:
- dependencias
- imports
- rutas
- Firebase
- navegación
- tests

Después:
```bash
flutter analyze
flutter test
```

Y QA manual de las áreas afectadas.

# 40. PRIORIDAD

Cuando haya conflicto entre una función nueva y mejorar una existente:

1. Fiabilidad
2. UX
3. Privacidad
4. Velocidad
5. Arquitectura
6. Funcionalidad
7. IA avanzada

Una IA espectacular sobre una app inestable no sirve.

# 41. PRINCIPIO FINAL

Ana no debe intentar ser:
> "la app que tiene de todo."

Debe intentar ser:
> **"la app que entiende lo que necesitas y te ayuda a hacerlo sin complicarte la vida."**

La IA es una herramienta.
El producto es Ana.
El usuario siempre mantiene el control.
