# Ana App - Memoria y Contexto del Asistente (AGENTS.md)

Este archivo es leído automáticamente por Antigravity al iniciar cualquier conversación en este repositorio (`ana_app`).
Define el contexto fundamental del proyecto, las decisiones clave tomadas en las sesiones de chat y las reglas que debes seguir.

---

## 🧠 Sistema de Memoria Persistente
Antes de proponer o realizar cualquier cambio importante, consulta los archivos de memoria en `.agents/memory/`:
- [.agents/memory/chat_history.md](file:///c:/Users/Hugo/ana_app/.agents/memory/chat_history.md): Historial de sesiones de chat, problemas resueltos y estado de las tareas.
- [.agents/memory/architecture_decisions.md](file:///c:/Users/Hugo/ana_app/.agents/memory/architecture_decisions.md): Decisiones técnicas, estructura Clean Architecture y esquema de Firebase.
- [.agents/memory/roadmap_and_preferences.md](file:///c:/Users/Hugo/ana_app/.agents/memory/roadmap_and_preferences.md): Preferencias del usuario, próximos pasos y funcionalidades pendientes.

> **Regla de Actualización:** Al finalizar cambios significativos o al inicio de nuevas etapas sugeridas por el usuario, actualiza `.agents/memory/chat_history.md` para mantener la continuidad entre conversaciones futuras.

---

## 🏛️ Arquitectura del Proyecto (Clean Architecture - Feature-First)
El proyecto fue completamente refactorizado desde una versión previa monolítica/híbrida con más de 115 errores de compilación hacia **Clean Architecture modular por características**.

Toda la aplicación reside bajo `lib/`:
```text
lib/
├── core/
│   ├── services/notification_service.dart   # Notificaciones locales con timezone
│   └── utils/list_extensions.dart           # Extensiones de utilidad
├── features/
│   ├── assistant/                           # Asistente de voz "Ana" (TTS y comandos)
│   ├── auth/                                # Autenticación reactiva con Firebase Auth
│   ├── calendar/                            # Eventos y calendario interactivo
│   ├── finances/                            # Finanzas, gráficos fl_chart, exportación PDF/CSV
│   ├── home/                                # Dashboard reactivo en tiempo real
│   ├── notes/                               # Notas de texto y notas dibujadas (Firebase Storage)
│   ├── reminders/                           # Recordatorios sincronizados (Firestore + Local Notifications)
│   ├── shopping/                            # Compras, productos recurrentes, historial y estadísticas
│   └── tasks/                               # Tareas pendientes y completadas
├── firebase_options.dart
└── main.dart                                # MultiProvider con notifiers y rutas centralizadas
```

Cada módulo en `features/<feature>` contiene internamente:
- `domain/`: Entidades puras, interfaces de repositorios y casos de uso individuales.
- `data/`: Modelos con serialización Firestore y repositorios de implementación tolerantes a nulos.
- `presentation/`: Notifiers (`ChangeNotifier` inyectados en `main.dart`) y pantallas/widgets.

---

## ⚙️ Reglas de Desarrollo y Compatibilidad
1. **Calidad de Código**: Todo cambio debe mantener `flutter analyze` con **0 errores y 0 advertencias**.
2. **Esquema de Firestore**:
   - `shopping`: Almacenado en la subcolección `shopping_lists/{userId}/items`.
   - `tasks`, `notes`, `events`, `finances`, `reminders`: Almacenados en colecciones raíz con campo `userId`.
   - Nunca acceder directamente con `FirebaseAuth.instance.currentUser!.uid` en constructores o campos inicializadores; usar getters seguros con fallback de string vacío.
3. **Estado Reactivo**:
   - La UI consume los Notifiers mediante `context.watch<T>()` o `Consumer<T>`, garantizando que el Dashboard (`HomePage`) y las pantallas se actualicen en tiempo real sin polling.
4. **Speech-to-Text**:
   - Actualmente deshabilitado temporalmente debido a compatibilidad de plugins de canal nativo; el asistente funciona con síntesis de voz (TTS), interfaz táctil y entrada de texto directa mientras se reincorpora STT.
