Proyecto Flutter "EcoTrack & RutaSegura Mobile". Arquitectura Limpia por capas ya creada:
- lib/domain/ (entidades)
- lib/data/ (models, dao, remote)
- lib/presentation/controllers/ y lib/presentation/views/

Reglas obligatorias:
1. PROHIBIDO poner lógica de negocio, SQL o HTTP dentro de build(). Los widgets son pasivos.
2. domain no importa nada de data ni presentation. data puede importar domain. presentation usa controllers.
3. Entidades de domain: inmutables (final), propiedades privadas con _, lista de inicialización, getters computados y assert() para validar.
4. Estado con ChangeNotifier + notifyListeners(); la vista usa ListenableBuilder solo en los widgets dinámicos.
5. SQL con columnas explícitas (nunca SELECT *) y whereArgs posicionales.
6. UI en Material 3 (useMaterial3: true).
7. Comenta el código en español, breve, explicando el porqué.
8. Todo recurso (StreamSubscription, AudioPlayer, controllers) se libera en dispose().
Paquetes: sqflite, path, http, sensors_plus, audioplayers, flutter_local_notifications, workmanager, flutter_test.