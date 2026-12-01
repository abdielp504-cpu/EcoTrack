# EcoTrack & RutaSegura Mobile

Aplicación móvil Flutter para registrar reportes y simular alertas de impacto en ruta.

## Integrantes

- Integrante 1: completar nombre
- Integrante 2: completar nombre
- Integrante 3: completar nombre
- Integrante 4: completar nombre

## Estructura del proyecto

- `lib/domain/`: entidades y contratos de repositorios y servicios del dominio.
- `lib/data/`: modelos, acceso local a datos, servicios remotos e implementaciones de repositorios.
- `lib/presentation/`: interfaz de usuario y coordinación de estado.
- `lib/presentation/controllers/`: controladores que gestionan el estado y las acciones de la presentación.
- `lib/presentation/views/`: pantallas y componentes visuales.

## Ejecutar la aplicación

```bash
flutter pub get
flutter run
```

## Ejecutar las pruebas

```bash
flutter test
```

## Compilar para Android

```bash
flutter build apk --release
```

El APK se genera en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

El APK es un artefacto local; no se sube a Git.

## Lista de verificación para probar en un teléfono Android

- [ ] Abrir las tres pantallas: lista de reportes, formulario de nuevo reporte y alerta de impacto.
- [ ] Crear un reporte, cerrar y volver a abrir la aplicación; comprobar que el reporte persiste.
- [ ] Simular un impacto y comprobar que se reproduce el sonido y aparece una notificación.
- [ ] Conceder el permiso de notificaciones cuando Android lo solicite y comprobar que las notificaciones están habilitadas.
