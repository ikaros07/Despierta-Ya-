import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Maneja la alarma: notificacion del sistema y sonido en bucle.
class AlarmaService {
  final FlutterLocalNotificationsPlugin _notif =
      FlutterLocalNotificationsPlugin();
  final AudioPlayer _player = AudioPlayer();
  bool _iniciado = false;

  Future<void> init() async {
    if (_iniciado) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _notif.initialize(settings);

    // Canal de alta prioridad para que suene aunque este en segundo plano.
    const canal = AndroidNotificationChannel(
      'alarma_parada',
      'Alarma de parada',
      description: 'Avisa cuando estas por llegar a tu parada',
      importance: Importance.max,
      playSound: true,
    );
    await _notif
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(canal);
    _iniciado = true;
  }

  Future<void> pedirPermisos() async {
    await _notif
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Dispara la alarma: notificacion de pantalla completa + sonido en bucle.
  Future<void> disparar(String nombreParada) async {
    const detalles = AndroidNotificationDetails(
      'alarma_parada',
      'Alarma de parada',
      channelDescription: 'Avisa cuando estas por llegar a tu parada',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      enableVibration: true,
    );
    await _notif.show(
      1,
      'Baja pronto',
      'Estas llegando a $nombreParada',
      const NotificationDetails(android: detalles),
    );

    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('alarma.mp3'));
    } catch (_) {
      // Si no hay asset de sonido, la notificacion alcanza.
    }
  }

  /// Detiene sonido y notificacion.
  Future<void> detener() async {
    await _player.stop();
    await _notif.cancel(1);
  }
}
