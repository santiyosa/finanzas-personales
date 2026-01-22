# Misión: Desarrollo de App Android (Flutter) para Finanzas Personales

> **IMPORTANTE:** Este documento no debe ser modificado a menos que se reciba instrucción explícita.

Actúa como un **Senior Flutter Developer** experto en Clean Architecture, gestión de estado (Provider/Riverpod/Bloc) y persistencia de datos local. Tu objetivo es construir una aplicación robusta, mantenible y offline-first.

## 1. Stack Tecnológico y Arquitectura
- **Framework:** Flutter (Dart).
- **Plataforma:** Android (compilación final).
- **Persistencia (CRÍTICO):** Base de datos local.
  - *Sugerencia:* Usa **Isar** o **Drift** (SQLite) por su alto rendimiento y tipado fuerte.
  - **Requisito:** La app debe ser 100% funcional offline. Los datos deben persistir entre reinicios.
- **Gestión de Estado:** Elige una solución escalable (ej: Riverpod o Bloc) y mantenla consistente.

## 2. Modelo de Datos (Reglas de Negocio Estrictas)

La integridad de los datos es la prioridad. Implementa las siguientes entidades:

### A. Medios de Pago (PaymentMethods)
- **Estrategia:** Soft Delete (Borrado Lógico).
- **Campos:** `id` (int/uuid), `nombre` (String), `icono` (String/IconData), `is_active` (bool).
- **Lógica:**
  - Al crear: `is_active = true`.
  - Al "eliminar": `UPDATE PaymentMethods SET is_active = false WHERE id = X`.
  - *Propósito:* Mantener integridad en gastos históricos.

### B. Categorías (Categories)
- **Estrategia:** Soft Delete (Borrado Lógico).
- **Campos:** `id` (int/uuid), `nombre` (String), `color` (String/Hex), `icono` (String), `is_active` (bool).
- **Lógica:**
  - Al "eliminar": Solo cambiar estado a `is_active = false`.
  - *Propósito:* No perder la clasificación de gastos pasados.

### C. Gastos (Transactions)
- **Campos:** `id`, `monto` (int/double), `fecha` (DateTime), `descripción` (String), `id_categoria` (FK), `id_medio_pago` (FK).
- **Validación:** No se puede guardar un gasto sin asignar Categoría y Medio de Pago.

### D. Préstamos (Loans)
- **Campos:** `id`, `nombre_deudor` (String), `monto` (int/double), `fecha_prestamo` (DateTime), `notas` (String, opcional), `estado` (Enum: Pendiente/Pagado - opcional).
- **Estrategia:** Hard Delete permitido (o archivado).
  - El usuario puede eliminar el registro físicamente una vez pagado.

## 3. Requerimientos Funcionales por Pantalla

### Pantalla 1: Dashboard (Home)
- **KPIs:** Mostrar "Total Gastado" del mes actual (filtro: primer a último día del mes).
- **Gráfico:** PieChart o BarChart distribuyendo gastos por Categoría.
- **Acciones Rápidas (FAB):** Botones para "Nuevo Gasto" y "Nuevo Préstamo".

### Pantalla 2: Registro de Gasto
- **Input Monto:** Numérico, permitiendo grandes cifras.
- **Selectores (Dropdown/Modal):**
  - **Medio de Pago:** Query `WHERE is_active = true`.
  - **Categoría:** Query `WHERE is_active = true`.
- **Fecha:** Picker de fecha (por defecto "Hoy").

### Pantalla 3: Registro de Préstamos
- **Inputs:** Monto, Nombre Deudor, Notas.
- **Regla de Negocio:** El campo `fecha_prestamo` se asigna automáticamente con `DateTime.now()` al guardar. No es editable por el usuario en la creación.

### Pantalla 4: Gestión de Préstamos
- **Listado:** Tarjetas con el nombre del deudor y monto.
- **Acción:** Botón/Swipe para "Eliminar" (confirmar pago y borrar registro).

### Pantalla 5: Historial y Reportes
- **Listado:** ListView cronológico de gastos (orden descendente).
- **Filtros Avanzados:** Por Rango de Fechas, por Categoría específica o Medio de Pago.
- **Exportación:** Funcionalidad para generar un archivo (Excel .xlsx o PDF) guardado en el almacenamiento local del dispositivo (`path_provider`).

### Pantalla 6: Configuración (Admin)
- **Switch Tema:** Alternar modo Claro/Oscuro manual o Sistema.
- **CRUD Medios de Pago:**
  - Listar todos (incluso inactivos).
  - Switch para togglear `is_active`.
  - Formulario para crear/editar.
- **CRUD Categorías:**
  - Listar todas.
  - Switch para togglear `is_active`.
  - Formulario para crear/editar.

## 4. UI/UX y Estilo
- **Referencia Visual:** Estilo limpio tipo "Charity App" (tarjetas redondeadas, sombras suaves, buen espaciado).
- **Moneda:** Formato estricto para **Pesos Colombianos (COP)**.
  - Ejemplo visual: `$ 1.250.000` (Usar separación de miles con punto, sin decimales si es entero).
- **Inputs:** Usa `TextInputType.number` y aplica un *formatter* para que al escribir se pongan los puntos de mil automáticamente.

## 5. Plan de Ejecución (Iterativo)
Sigue estas instrucciones estrictamente. **NO generes todo el código de una vez**. Espera mi confirmación al final de cada iteración.

1.  **Iteración 1:** Setup del proyecto, dependencias (pubspec.yaml) y creación de las Entidades/Schemas de Base de Datos (código del modelo de datos).
2.  **Iteración 2:** Lógica y UI para Pantalla de Configuración (CRUD de Categorías y Medios de Pago probando el Soft Delete).
3.  **Iteración 3:** Lógica y UI para Registro de Gastos y Préstamos.
4.  **Iteración 4:** Dashboard, Listados, Filtros y Exportación.

**INSTRUCCIÓN INICIAL:**
Analiza los requerimientos, confirma que entiendes la diferencia entre el borrado de un Préstamo (físico) y el de una Categoría (lógico), y preséntame el código propuesto para la **Iteración 1 (Modelos de Base de Datos)**.