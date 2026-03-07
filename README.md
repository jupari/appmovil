# AppMovil — Registro de Tareas en Línea de Producción

Aplicación móvil Flutter para registrar y gestionar tareas en una línea de producción (manufactura y maquila).

## Características

- **Dashboard**: Resumen con estadísticas de tareas por estado.
- **Gestión de Tareas**: Crear, editar, eliminar y filtrar tareas con estados (Pendiente, En Proceso, Completada, Cancelada) y prioridades (Baja, Media, Alta).
- **Líneas de Producción**: Administrar las líneas de producción disponibles.
- **Trabajadores**: Registrar y gestionar el personal asignado a las tareas.
- **Persistencia local**: Base de datos SQLite integrada (sin necesidad de conexión a internet).

## Tecnologías

- Flutter 3 / Dart 3
- `sqflite` — Base de datos SQLite local
- `provider` — Gestión de estado
- `intl` — Formato de fechas en español

## Estructura del proyecto

```
lib/
├── main.dart              # Punto de entrada
├── app.dart               # MaterialApp con tema y providers
├── models/                # Modelos de datos
│   ├── tarea.dart
│   ├── linea_produccion.dart
│   └── trabajador.dart
├── database/              # Capa de persistencia SQLite
│   └── database_helper.dart
├── providers/             # Estado (ChangeNotifier)
│   ├── tarea_provider.dart
│   ├── linea_provider.dart
│   └── trabajador_provider.dart
├── screens/               # Pantallas de la app
│   ├── inicio_screen.dart
│   ├── tareas_screen.dart
│   ├── form_tarea_screen.dart
│   ├── detalle_tarea_screen.dart
│   ├── lineas_screen.dart
│   └── trabajadores_screen.dart
├── widgets/               # Componentes reutilizables
│   └── tarea_card.dart
└── utils/
    └── constantes.dart
```

## Cómo ejecutar

```bash
flutter pub get
flutter run
```

