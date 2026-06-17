import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationsService {
  static final NotificationsService _instance = NotificationsService._();
  factory NotificationsService() => _instance;
  NotificationsService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  static const _bgPermChannel = MethodChannel('com.marc.dinerox/background_permissions');

  static const _channelId = 'night_review_channel_v2';
  static const _channelName = 'Revisión nocturna';
  static const _notificationId = 0;

  bool _pendingReview = false;
  bool get pendingReview => _pendingReview;
  bool _initialized = false;
  bool _permissionGranted = false;
  String? _initError;

  void consumePendingReview() {
    _pendingReview = false;
  }

  Future<bool> isIgnoringBatteryOptimizations() async {
    if (!Platform.isAndroid) return true;
    try {
      final bool result = await _bgPermChannel.invokeMethod('isIgnoringBatteryOptimizations');
      return result;
    } catch (e) {
      return true;
    }
  }

  Future<void> requestIgnoreBatteryOptimizations() async {
    if (!Platform.isAndroid) return;
    try {
      await _bgPermChannel.invokeMethod('requestIgnoreBatteryOptimizations');
    } catch (_) {}
  }

  Future<bool> isChineseDevice() async {
    if (!Platform.isAndroid) return false;
    try {
      final bool result = await _bgPermChannel.invokeMethod('isChineseDevice');
      return result;
    } catch (e) {
      return false;
    }
  }

  Future<bool> openAutostartSettings() async {
    if (!Platform.isAndroid) return false;
    try {
      final bool result = await _bgPermChannel.invokeMethod('openAutostartSettings');
      return result;
    } catch (e) {
      return false;
    }
  }

  void Function()? onNotificationTap;

  /// Inicializa el plugin de notificaciones locales, configurando la zona horaria local
  /// y creando el canal de alta importancia en Android.
  Future<bool> init() async {
    if (_initialized) return true;
    _initError = null;

    try {
      tz.initializeTimeZones();

      try {
        final dynamic tzInfo = await FlutterTimezone.getLocalTimezone();
        String timeZoneName = 'UTC';
        if (tzInfo is String) {
          timeZoneName = tzInfo;
        } else if (tzInfo != null) {
          try {
            timeZoneName = tzInfo.identifier as String;
          } catch (_) {
            try {
              timeZoneName = (tzInfo.name ?? tzInfo.toString()) as String;
            } catch (_) {
              timeZoneName = tzInfo.toString();
            }
          }
        }
        tz.setLocalLocation(tz.getLocation(timeZoneName));
      } catch (e) {
        debugPrint('[NotificationsService] Error al configurar zona horaria local, usando UTC: $e');
        tz.setLocalLocation(tz.UTC);
      }

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      final initialized = await _plugin.initialize(
        const InitializationSettings(
          android: androidSettings,
          iOS: iosSettings,
        ),
        onDidReceiveNotificationResponse: _onNotificationTap,
      );

      _initialized = initialized ?? false;
      if (!_initialized) {
        _initError = 'El plugin nativo de notificaciones retornó "false" durante la inicialización.';
        debugPrint('[NotificationsService] ❌ $_initError');
      }

      if (_initialized && Platform.isAndroid) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          const channel = AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: 'Recordatorio diario para revisar movimientos',
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
          );
          await androidPlugin.createNotificationChannel(channel);
        }
        _permissionGranted = await androidPlugin?.areNotificationsEnabled() ?? false;
      }

      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
        _pendingReview = true;
      }

      return _initialized;
    } catch (e, stack) {
      _initError = e.toString();
      debugPrint('[NotificationsService] ❌ Excepción crítica al inicializar: $e\n$stack');
      _initialized = false;
      return false;
    }
  }

  /// Pide de manera interactiva el permiso de notificaciones y alarmas exactas en Android
  Future<bool> requestPermission() async {
    await init();
    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        final result = await androidPlugin.requestNotificationsPermission();
        _permissionGranted = result == true;

        try {
          await androidPlugin.requestExactAlarmsPermission();
        } catch (_) {}

        return _permissionGranted;
      }
    }
    _permissionGranted = true;
    return _permissionGranted;
  }

  /// Programa la revisión nocturna diaria usando la hora local (wallClockTime) y alarma exacta.
  /// Implementa un fallback automático a alarmas inexactas en caso de no poseer el permiso correspondiente.
  Future<({bool success, String? error})> scheduleNightReview(int hour, int minute) async {
    await init();
    if (!_initialized) {
      return (success: false, error: _initError ?? 'Servicio no inicializado');
    }

    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      _permissionGranted = await androidPlugin?.areNotificationsEnabled() ?? false;
    }

    if (!_permissionGranted) {
      return (
        success: false,
        error: 'El permiso de notificaciones está desactivado.',
      );
    }

    try {
      await _plugin.cancel(_notificationId);

      final nowLocal = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        nowLocal.year,
        nowLocal.month,
        nowLocal.day,
        hour,
        minute,
      );

      if (scheduledDate.isBefore(nowLocal)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final details = const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Recordatorio diario para revisar movimientos',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
          autoCancel: true,
          ongoing: false,
        ),
      );

      try {
        await _plugin.zonedSchedule(
          _notificationId,
          'Revisión nocturna',
          'Toca aquí para repasar los movimientos del día',
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.wallClockTime,
        );
      } catch (scheduleError) {
        // Fallback a alarma inexacta si no se tienen permisos de alarma exacta
        try {
          await _plugin.zonedSchedule(
            _notificationId,
            'Revisión nocturna',
            'Toca aquí para repasar los movimientos del día',
            scheduledDate,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.time,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.wallClockTime,
          );
        } catch (fallbackError) {
          return (success: false, error: fallbackError.toString());
        }
      }

      return (success: true, error: null);
    } catch (e) {
      return (success: false, error: e.toString());
    }
  }

  /// Cancela el recordatorio de revisión nocturna.
  Future<void> cancelNightReview() async {
    await init();
    if (_initialized) {
      await _plugin.cancel(_notificationId);
    }
  }

  /// Reprograma el recordatorio diario utilizando minutos transcurridos desde medianoche (del tipo 0-1439).
  Future<void> rescheduleFromDb(int totalMinutes) async {
    final hour = totalMinutes ~/ 60;
    final minute = totalMinutes % 60;
    await scheduleNightReview(hour, minute);
  }

  /// Verifica si existe una notificación pendiente programada. Si falta, la vuelve a programar.
  Future<void> verifyOrReschedule(int totalMinutes) async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      final hasReviewAlarm = pending.any((n) => n.id == _notificationId);
      if (!hasReviewAlarm) {
        await rescheduleFromDb(totalMinutes);
      }
    } catch (e) {
      debugPrint('[NotificationsService] Error al verificar o reprogramar alarmas: $e');
    }
  }

  void _onNotificationTap(NotificationResponse response) {
    _pendingReview = true;
    if (onNotificationTap != null) {
      onNotificationTap!.call();
    }
  }
}
