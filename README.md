# 💰 Finanzas App - Gestión de Finanzas Personales

<div align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/SQLite-07405E?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite" />
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
</div>

<div align="center">
  <h3>📱 Aplicación móvil para el control y gestión de finanzas personales</h3>
  <p>Una solución completa y offline-first para administrar tus gastos, ingresos y préstamos de manera eficiente</p>
</div>

---

## 📋 Tabla de Contenidos

- [🚀 Características](#-características)
- [🛠️ Tecnologías Utilizadas](#️-tecnologías-utilizadas)
- [📱 Capturas de Pantalla](#-capturas-de-pantalla)
- [⚡ Instalación Rápida](#-instalación-rápida)
- [🔧 Configuración del Proyecto](#-configuración-del-proyecto)
- [📖 Uso de la Aplicación](#-uso-de-la-aplicación)
- [🏗️ Arquitectura](#️-arquitectura)
- [📂 Estructura del Proyecto](#-estructura-del-proyecto)
- [🧪 Testing](#-testing)
- [📦 Build y Distribución](#-build-y-distribución)
- [🤝 Contribuir](#-contribuir)
- [📄 Licencia](#-licencia)

---

## 🚀 Características

### ✨ Funcionalidades Principales

- **💸 Registro de Gastos**: Registra y categoriza tus gastos diarios con facilidad
- **🏦 Gestión de Préstamos**: Administra préstamos otorgados y pendientes de cobro
- **📊 Dashboard Inteligente**: Visualiza tus finanzas con gráficos y estadísticas en tiempo real
- **🗂️ Categorías Personalizables**: Crea y gestiona categorías con iconos y colores
- **💳 Métodos de Pago**: Administra diferentes formas de pago (efectivo, tarjetas, etc.)
- **🔍 Filtros Avanzados**: Filtra transacciones por fecha, categoría, método de pago y más
- **📋 Exportación de Datos**: Exporta reportes en formato Excel y PDF
- **🌙 Modo Oscuro**: Interfaz adaptable con tema claro y oscuro
- **📱 100% Offline**: Funciona completamente sin conexión a internet

### 🔧 Características Técnicas

- **⚡ Navegación Inteligente**: Navegación fluida entre campos de formulario
- **🔄 Sincronización de Estado**: Gestión eficiente del estado con Riverpod
- **💾 Respaldo Automático**: Sistema de backup antes de limpiar datos
- **🎨 UI/UX Moderna**: Diseño siguiendo Material Design 3
- **🔒 Datos Seguros**: Almacenamiento local seguro con SQLite
- **♻️ Lógica AND en Filtros**: Filtros combinables para búsquedas precisas

---

## 🛠️ Tecnologías Utilizadas

### 🎯 Frontend & Framework
- **Flutter 3.19+** - Framework de desarrollo multiplataforma
- **Dart 3.3+** - Lenguaje de programación

### 📦 Gestión de Estado
- **Riverpod 2.4+** - Gestión reactiva del estado
- **StateNotifier** - Manejo de estado complejo

### 💾 Base de Datos & Persistencia
- **SQLite (sqflite)** - Base de datos local
- **Shared Preferences** - Configuraciones de usuario

### 📊 Visualización de Datos
- **FL Chart** - Gráficos interactivos
- **Material Design 3** - Sistema de diseño

### 📋 Exportación & Reportes
- **Excel Package** - Generación de archivos Excel
- **PDF Package** - Creación de documentos PDF
- **Path Provider** - Gestión de rutas del sistema

### 🌐 Internacionalización
- **Intl Package** - Formateo de fechas y moneda
- **Localización es_CO** - Configuración para Colombia

### 🎨 UI/UX
- **Material Icons** - Iconografía consistente
- **Custom Themes** - Temas personalizables
- **Responsive Design** - Adaptable a diferentes pantallas

---

## 📱 Capturas de Pantalla

> 📝 **Nota**: Las capturas de pantalla se actualizarán próximamente

| Dashboard | Registro de Gastos | Filtros |
|-----------|-------------------|---------|
| 🏠 Vista principal con estadísticas | ➕ Formulario de nuevo gasto | 🔍 Panel de filtros avanzados |

---

## ⚡ Instalación Rápida

### 📥 Opción 1: APK Pre-compilada (Recomendada)

```bash
# Descargar e instalar la APK directamente
# Ubicación: build/app/outputs/flutter-apk/app-release.apk
# Tamaño: ~57MB
```

### 🛠️ Opción 2: Desde Código Fuente

#### Prerrequisitos

```bash
# Verificar versiones mínimas
flutter --version  # Flutter 3.19.0 o superior
dart --version     # Dart 3.3.0 o superior
```

#### Instalación

```bash
# 1. Clonar el repositorio
git clone https://github.com/tu-usuario/finanzas_app.git
cd finanzas_app

# 2. Instalar dependencias
flutter pub get

# 3. Ejecutar en modo debug
flutter run

# 4. O construir APK de release
flutter build apk --release
```

---

## 🔧 Configuración del Proyecto

### 🏗️ Configuración Inicial

```bash
# 1. Configurar el entorno Flutter
flutter doctor

# 2. Configurar dispositivo/emulador Android
flutter devices

# 3. Instalar dependencias del proyecto
flutter pub get

# 4. Generar archivos de código (si es necesario)
flutter packages pub run build_runner build
```

### 📱 Configuración de Android

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<!-- Permisos necesarios ya configurados -->
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### ⚙️ Variables de Entorno

```bash
# No se requieren variables de entorno especiales
# La app funciona 100% offline
```

---

## 📖 Uso de la Aplicación

### 🏠 Dashboard
- **Vista principal** con estadísticas del mes actual
- **Gráfico circular** de gastos por categoría
- **Accesos rápidos** a funciones principales
- **Estadísticas de préstamos** pendientes y cobrados

### 💸 Gestión de Gastos
1. **Crear gasto**: Tap en botón ➕ flotante
2. **Completar formulario**: Monto, categoría, método de pago, descripción
3. **Navegar entre campos**: Usando teclado o tap
4. **Guardar**: Confirmar el registro

### 🔍 Filtros y Búsqueda
- **Por fechas**: Seleccionar rango personalizado
- **Por categoría**: Filtrar por tipo de gasto
- **Por método de pago**: Efectivo, tarjetas, etc.
- **Búsqueda de texto**: En descripciones
- **Lógica AND**: Combinar múltiples filtros

### 📊 Reportes y Exportación
- **Excel**: Tablas detalladas con resúmenes
- **PDF**: Reportes visuales con gráficos
- **Filtros aplicados**: Solo datos seleccionados
- **Guardado automático**: En carpeta Descargas

### ⚙️ Configuración
- **Temas**: Claro, oscuro, automático
- **Categorías**: Crear, editar, desactivar
- **Métodos de pago**: Gestión completa
- **Respaldo de datos**: Exportar antes de limpiar
- **Limpieza segura**: Con confirmaciones múltiples

---

## 🏗️ Arquitectura

### 📐 Patrón de Arquitectura
```
Finanzas App - Clean Architecture + MVVM
├── Presentation Layer (UI)
│   ├── Screens (Pantallas)
│   ├── Widgets (Componentes UI)
│   └── Providers (Estado con Riverpod)
├── Domain Layer (Lógica de Negocio)
│   ├── Models (Entidades)
│   ├── Repositories (Interfaces)
│   └── Use Cases (Casos de uso)
└── Data Layer (Datos)
    ├── Repositories (Implementaciones)
    ├── Services (Servicios)
    └── Database (SQLite local)
```

### 🔄 Flujo de Datos
```mermaid
graph TD
    A[UI Screen] --> B[Provider/StateNotifier]
    B --> C[Repository]
    C --> D[Database Service]
    D --> E[SQLite Database]
    E --> D
    D --> C
    C --> B
    B --> A
```

---

## 📂 Estructura del Proyecto

```
finanzas_app/
├── lib/
│   ├── main.dart                 # Punto de entrada
│   ├── models/                   # Entidades de datos
│   │   ├── category.dart
│   │   ├── transaction.dart
│   │   ├── loan.dart
│   │   └── payment_method.dart
│   ├── providers/                # Gestión de estado (Riverpod)
│   │   ├── theme_provider.dart
│   │   ├── transaction_provider.dart
│   │   ├── category_provider.dart
│   │   └── payment_method_provider.dart
│   ├── repositories/             # Acceso a datos
│   │   ├── transaction_repository.dart
│   │   ├── category_repository.dart
│   │   ├── loan_repository.dart
│   │   └── payment_method_repository.dart
│   ├── screens/                  # Pantallas de la aplicación
│   │   ├── dashboard_screen.dart
│   │   ├── transaction_form_screen.dart
│   │   ├── transaction_history_screen.dart
│   │   ├── loan_form_screen.dart
│   │   ├── loans_screen.dart
│   │   ├── categories_screen.dart
│   │   ├── payment_methods_screen.dart
│   │   └── advanced_config_screen.dart
│   ├── services/                 # Servicios de aplicación
│   │   ├── database_service.dart
│   │   ├── excel_export_service.dart
│   │   ├── pdf_export_service.dart
│   │   └── file_manager_service.dart
│   └── utils/                    # Utilidades
│       ├── date_formatter.dart
│       └── constants.dart
├── android/                      # Configuración Android
├── test/                         # Tests unitarios
├── pubspec.yaml                  # Dependencias
└── README.md                     # Este archivo
```

---

## 🧪 Testing

### 🔍 Ejecutar Tests

```bash
# Tests unitarios
flutter test

# Tests de integración
flutter test integration_test/

# Coverage de código
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

### 📊 Tests Implementados
- ✅ **Tests de modelos** - Validación de entidades
- ✅ **Tests de base de datos** - CRUD operations
- ✅ **Tests de formateo** - Utilidades de fecha y moneda
- 🚧 **Tests de widgets** - En desarrollo
- 🚧 **Tests de integración** - En desarrollo

---

## 📦 Build y Distribución

### 🏗️ Comandos de Build

```bash
# APK de debug
flutter build apk --debug

# APK de release (producción)
flutter build apk --release

# APK con split por arquitectura (menor tamaño)
flutter build apk --split-per-abi

# App Bundle para Google Play
flutter build appbundle --release
```

### 📱 Configuración de Release

```bash
# android/app/build.gradle
# Configuración de firma ya incluida
signingConfigs {
    release {
        // Configuración de llaves de firma
    }
}
```

### 📊 Optimizaciones Incluidas
- ✅ **Tree-shaking** de iconos (99.4% reducción)
- ✅ **Ofuscación de código** en release
- ✅ **Compresión de assets**
- ✅ **Optimización de imágenes**

---

## 🤝 Contribuir

### 🛠️ Configuración para Desarrollo

```bash
# 1. Fork del repositorio
git fork https://github.com/tu-usuario/finanzas_app.git

# 2. Crear rama de feature
git checkout -b feature/nueva-funcionalidad

# 3. Hacer cambios y commit
git add .
git commit -m "feat: añadir nueva funcionalidad"

# 4. Push y crear Pull Request
git push origin feature/nueva-funcionalidad
```

### 📋 Lineamientos de Contribución

#### Estilo de Código
- **Dart Analysis**: Seguir las reglas en `analysis_options.yaml`
- **Formato**: Usar `flutter format .` antes de commit
- **Nomenclatura**: CamelCase para clases, snake_case para variables

#### Commits
- **Conventional Commits**: `feat:`, `fix:`, `docs:`, `style:`
- **Mensajes descriptivos**: Explicar qué y por qué
- **Commits atómicos**: Un cambio por commit

#### Pull Requests
- **Descripción clara** del cambio
- **Tests incluidos** para nueva funcionalidad
- **Screenshots** para cambios de UI
- **Documentación** actualizada si es necesario

### 🐛 Reportar Bugs
1. **Buscar issues existentes** antes de crear uno nuevo
2. **Template de bug report** con pasos para reproducir
3. **Logs y screenshots** cuando sea posible
4. **Información del dispositivo** y versión de la app

### 💡 Solicitar Features
1. **Describir el problema** que resuelve la feature
2. **Casos de uso** específicos
3. **Mockups o wireframes** si aplica
4. **Consideraciones técnicas** si las hay

---

## 📄 Licencia

Este proyecto está licenciado bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para detalles.

```
MIT License

Copyright (c) 2026 Finanzas App

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 👨‍💻 Autor

**GitHub Copilot & Development Team**
- 📧 Email: [contacto@finanzas-app.com](mailto:contacto@finanzas-app.com)
- 💼 LinkedIn: [Finanzas App](https://linkedin.com/company/finanzas-app)
- 🐦 Twitter: [@FinanzasApp](https://twitter.com/FinanzasApp)

---

## 🙏 Reconocimientos

- **Flutter Team** - Por el increíble framework
- **Riverpod Community** - Por la excelente gestión de estado
- **Material Design** - Por las guías de diseño
- **Contributors** - Por todas las contribuciones y feedback

---

## 📞 Soporte

### 💬 Canales de Soporte
- **GitHub Issues**: Para bugs y features
- **Discussions**: Para preguntas y ideas
- **Email**: Para soporte directo
- **Wiki**: Para documentación extendida

### ❓ FAQ

**¿La app requiere internet?**
No, la aplicación funciona 100% offline. Todos los datos se almacenan localmente.

**¿Mis datos están seguros?**
Sí, todos los datos se almacenan únicamente en tu dispositivo. No se envía información a servidores externos.

**¿Puedo exportar mis datos?**
Sí, puedes exportar reportes en formato Excel y PDF desde la aplicación.

**¿Funciona en iOS?**
Actualmente solo está disponible para Android, pero Flutter permite portar a iOS fácilmente.

---

<div align="center">
  <p>⭐ Si este proyecto te ha sido útil, no olvides darle una estrella ⭐</p>
  <p>🚀 ¡Construido con ❤️ usando Flutter!</p>
</div>
