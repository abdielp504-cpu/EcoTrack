# Reporte técnico

## EcoTrack & RutaSegura Mobile

**Integrantes**

- Abdiel Farid Pech Tec
- Angel Daniel Hernandez Hernandez
- Ricardo de Jesus Ruiz Us
- Julian Eliazar Ku Estrella

**Repositorio:** [abdielp504-cpu/EcoTrack](https://github.com/abdielp504-cpu/EcoTrack)  
**Fecha:** 30 de noviembre de 2026

## Arquitectura

La aplicación organiza el código con Clean Architecture. `domain/` contiene la entidad `Reporte` y el contrato `ReporteRepository`; `data/` implementa persistencia local con `ReporteDao`, acceso remoto con `ApiService` y el repositorio concreto `ReporteRepositoryImpl`. `ReporteModel` convierte los datos entre mapas y la entidad. En `presentation/`, los controladores coordinan los casos de uso y las vistas presentan reportes, el formulario y la alerta de emergencia. `NavigationView` ofrece el acceso Material 3 a las tres pantallas.

`ReporteController` depende del contrato del repositorio y del notificador; `EmergenciaController` coordina la lectura del sensor, el sonido y las notificaciones. La composición de dependencias se realiza en `main.dart`.

## Diagrama UML de clases

```mermaid
classDiagram
direction TB

class Reporte {
  +int? id
  +String codigo
  +String titulo
  +String descripcion
  +String categoria
  +int prioridad
  +DateTime fecha
  +bool sincronizado
  +bool esUrgente
  +copiarCon()
}

class ReporteRepository {
  <<interface>>
  +obtenerTodos()
  +agregar(reporte)
  +obtenerPendientes()
  +sincronizar()
}

class ReporteRepositoryImpl {
  +obtenerTodos()
  +agregar(reporte)
  +sincronizar()
  +close()
}

class ReporteDao {
  +insertar(reporte)
  +obtenerTodos()
  +obtenerNoSincronizados()
  +marcarSincronizado(id)
}

class ReporteModel {
  +desdeEntidad(reporte)
  +fromMap(mapa)
  +toMap()
  +toEntity()
}

class ApiService {
  +obtenerDatos(token)
  +enviarReporte(datos, token)
  +close()
}

class ReporteController {
  +cargar()
  +agregar(reporte)
  +sincronizar()
  +filtrarPorPrioridad(prioridad)
}

class EmergenciaController {
  +iniciar()
  +simularImpacto()
  +cancelar()
  +silenciarAlerta()
}

class NotificationService {
  +inicializar()
  +mostrar(titulo, cuerpo)
  +mostrarNotificacion(titulo, cuerpo)
}

class Notificador {
  <<interface>>
  +mostrarNotificacion(titulo, cuerpo)
}

class NavigationView
class ListaReportesView
class FormularioReporteView
class EmergenciaView

ReporteModel --|> Reporte
ReporteRepositoryImpl ..|> ReporteRepository
ReporteRepositoryImpl --> ReporteDao : persistencia
ReporteRepositoryImpl --> ApiService : sincronizacion
ReporteRepositoryImpl ..> ReporteModel : mapea
ReporteController --> ReporteRepository
ReporteController --> Notificador
NotificationService ..|> Notificador
EmergenciaController --> NotificationService
NavigationView --> ReporteController
NavigationView --> EmergenciaController
NavigationView --> ListaReportesView
NavigationView --> FormularioReporteView
NavigationView --> EmergenciaView
ListaReportesView --> ReporteController
FormularioReporteView --> ReporteController
EmergenciaView --> EmergenciaController
```

## Verificación de pruebas

Ejecución: `flutter test --reporter expanded`. La suite finalizó correctamente con 15 pruebas.

![Captura del resultado de flutter test: All tests passed!](./captura_flutter_test.svg)

*Resultado de la ejecución: `All tests passed!`.*
