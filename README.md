# ToDo List App (Flutter Mobile)

Una aplicación móvil moderna y elegante para la gestión de tareas, desarrollada con **Flutter**. La aplicación ofrece una interfaz intuitiva con soporte para temas oscuros, gestión de prioridades y filtrado avanzado.

## 🚀 Características Principales

*   **Gestión CRUD completa:** Crea, visualiza, edita y elimina tareas.
*   **Prioridades:** Clasifica tus tareas por importancia (Alta, Media, Baja).
*   **Filtrado Avanzado:** Filtra por estado (completada/pendiente), prioridad o términos de búsqueda.
*   **Ordenamiento:** Ordena por fecha de creación, título o prioridad.
*   **Indicador de Progreso:** Visualiza rápidamente el porcentaje de tareas completadas.
*   **Interfaz Adaptativa:** Diseño "Deep Dark" optimizado para pantallas móviles.
*   **Sincronización:** Conexión con API REST para persistencia de datos.

## 🏗️ Arquitectura del Proyecto

La aplicación sigue una **Arquitectura en Capas (Layered Architecture)**, lo que permite una clara separación de responsabilidades y facilita el mantenimiento y la escalabilidad.

### Estructura de Directorios

```text
lib/
├── core/                # Lógica de negocio y servicios (Capa de Datos/Dominio)
│   ├── models/          # Modelos de datos (Entities)
│   ├── services/        # Servicios de API y lógica de red
│   └── constants.dart   # Configuraciones globales y URLs
└── View/                # Interfaz de Usuario (Capa de Presentación)
    ├── screens/         # Pantallas principales de la aplicación
    └── widgets/         # Componentes reutilizables de la UI
```

### Capas de la Aplicación

1.  **Capa de Presentación (View):**
    *   **Screens:** Manejan el estado local de la pantalla y la navegación. Utilizan `StatefulWidget` para reaccionar a los cambios de datos.
    *   **Widgets:** Componentes atómicos y reutilizables (botones, tarjetas, barras de filtro) que reciben datos y notifican eventos.

2.  **Capa de Negocio/Datos (Core):**
    *   **Services (TaskService):** Actúa como el motor de la aplicación. Gestiona todas las peticiones HTTP (GET, POST, PUT, PATCH, DELETE) hacia el backend. Incluye manejo de errores personalizado (ApiException) y tiempos de espera (timeouts).
    *   **Models (Task):** Define la estructura de los datos y proporciona métodos de serialización (fromJson, toJson) y clonación (copyWith).

### Flujo de Datos

1.  El usuario interactúa con un **Widget** o **Screen**.
2.  La Screen invoca un método del **Service**.
3.  El Service realiza la petición a la **API REST** y transforma la respuesta JSON en un objeto de **Modelo**.
4.  La Screen recibe el resultado y actualiza su estado interno (setState), lo que provoca una reconstrucción de la UI con los nuevos datos.

## 🛠️ Tecnologías Utilizadas

*   **Flutter & Dart:** Framework y lenguaje principal.
*   **HTTP Package:** Para la comunicación con servicios externos.
*   **Material 3:** Sistema de diseño para una estética moderna.

## ⚙️ Configuración Local

1.  Asegúrate de tener instalado el [Flutter SDK](https://docs.flutter.dev/get-started/install).
2.  Clona el repositorio.
3.  Entra en la carpeta del proyecto: `cd todo_list`.
4.  Ejecuta `flutter pub get` para instalar las dependencias.
5.  Configura la URL base de tu API en `lib/core/constants.dart`.
6.  Lanza la aplicación con `flutter run`.
