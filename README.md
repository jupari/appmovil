# AppMovil – Registro de Tareas en Línea Productiva

Aplicación móvil desarrollada con **Flutter** para registrar, gestionar y dar seguimiento a las tareas que se ejecutan dentro de una línea de producción industrial.

---

## 📋 Descripción

**AppMovil** es una herramienta diseñada para operarios y supervisores de líneas productivas. Permite registrar en tiempo real las tareas realizadas en cada estación de trabajo, facilitando el control de avance, la trazabilidad de operaciones y la detección de cuellos de botella en el proceso productivo.

---

## 🎯 Objetivo

Digitalizar el registro de tareas en una línea productiva, eliminando el uso de formularios en papel, reduciendo errores humanos y proporcionando información actualizada sobre el estado de la producción.

---

## ✨ Características

- ✅ Registro de tareas por operario y estación de trabajo
- 📊 Visualización del estado de la línea productiva en tiempo real
- 🔍 Consulta del historial de tareas realizadas
- 🔔 Notificaciones y alertas ante tareas pendientes o retrasadas
- 👥 Gestión de usuarios con roles (operario, supervisor, administrador)
- 📱 Interfaz optimizada para dispositivos móviles (Android e iOS)
- 🔒 Autenticación segura de usuarios

---

## 🛠️ Tecnologías Utilizadas

| Tecnología | Uso |
|---|---|
| [Flutter](https://flutter.dev/) | Framework principal de desarrollo móvil |
| [Dart](https://dart.dev/) | Lenguaje de programación |
| [Provider / Riverpod](https://riverpod.dev/) | Gestión de estado |
| REST API | Comunicación con el servidor backend |

---

## 📦 Requisitos Previos

Antes de ejecutar el proyecto, asegúrate de tener instalado:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (versión 3.0 o superior)
- [Dart SDK](https://dart.dev/get-dart) (incluido con Flutter)
- [Android Studio](https://developer.android.com/studio) o [VS Code](https://code.visualstudio.com/) con las extensiones de Flutter y Dart
- Un emulador Android/iOS o un dispositivo físico conectado

Verifica tu entorno de Flutter ejecutando:

```bash
flutter doctor
```

---

## 🚀 Instalación y Configuración

1. **Clona el repositorio:**

   ```bash
   git clone https://github.com/jupari/appmovil.git
   cd appmovil
   ```

2. **Instala las dependencias:**

   ```bash
   flutter pub get
   ```

3. **Configura las variables de entorno** (URL del backend, credenciales, etc.) en el archivo correspondiente dentro de `lib/config/` o en un archivo `.env`.

4. **Ejecuta la aplicación:**

   ```bash
   flutter run
   ```

   Para un dispositivo específico:

   ```bash
   flutter run -d <device_id>
   ```

---

## 📂 Estructura del Proyecto

```
appmovil/
├── android/               # Configuración nativa Android
├── ios/                   # Configuración nativa iOS
├── lib/
│   ├── config/            # Configuración de la app (rutas, constantes, entorno)
│   ├── models/            # Modelos de datos (Tarea, Usuario, Línea, etc.)
│   ├── providers/         # Gestión de estado
│   ├── screens/           # Pantallas de la aplicación
│   │   ├── auth/          # Pantallas de autenticación
│   │   ├── dashboard/     # Panel principal
│   │   └── tasks/         # Registro y listado de tareas
│   ├── services/          # Servicios de API y lógica de negocio
│   ├── widgets/           # Widgets reutilizables
│   └── main.dart          # Punto de entrada de la aplicación
├── test/                  # Pruebas unitarias y de integración
├── pubspec.yaml           # Dependencias del proyecto
└── README.md
```

---

## 🧪 Pruebas

Para ejecutar las pruebas del proyecto:

```bash
# Pruebas unitarias
flutter test

# Pruebas de integración
flutter test integration_test/
```

---

## 📱 Generación de APK / IPA

**Android (APK de release):**

```bash
flutter build apk --release
```

**iOS:**

```bash
flutter build ios --release
```

---

## 🤝 Contribución

¡Las contribuciones son bienvenidas! Por favor sigue estos pasos:

1. Haz un fork del repositorio.
2. Crea una rama con tu funcionalidad: `git checkout -b feature/nueva-funcionalidad`
3. Realiza tus cambios y haz commit: `git commit -m "Agrega nueva funcionalidad"`
4. Sube tu rama: `git push origin feature/nueva-funcionalidad`
5. Abre un Pull Request describiendo tus cambios.

---

## 📄 Licencia

Este proyecto está bajo la licencia **MIT**. Consulta el archivo [LICENSE](LICENSE) para más detalles.

---

## 📞 Contacto

Para dudas o sugerencias, abre un [issue](https://github.com/jupari/appmovil/issues) en este repositorio.
