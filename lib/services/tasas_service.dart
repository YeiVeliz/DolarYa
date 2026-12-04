import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:home_widget/home_widget.dart';
import 'package:workmanager/workmanager.dart';

class TasasData {
  final double bcvUsd;
  final double bcvEur;
  final double usdt;
  final String updatedAt;

  TasasData({
    required this.bcvUsd,
    required this.bcvEur,
    required this.usdt,
    required this.updatedAt,
  });
}

class TasasService {
  static const String appGroupId = 'group.com.tuapp.tasasWidgetApp';
  static const String androidWidgetName = 'TasasWidgetProvider';
  static const String qualifiedAndroidName =
      'com.tuapp.tasas_widget_app.TasasWidgetProvider';
  static const String iosWidgetName = 'TasasWidget';
  static const String taskName = 'actualizarTasasTask';
  static const Duration _timeout = Duration(seconds: 15);

  /// Consulta las 3 tasas en paralelo y actualiza el widget nativo (Android e iOS).
  static Future<TasasData> obtenerYActualizarWidget() async {
    if (Platform.isIOS) {
      await HomeWidget.setAppGroupId(appGroupId);
    }

    final respuestas = await Future.wait([
      http
          .get(Uri.parse('https://ve.dolarapi.com/v1/dolares/oficial'))
          .timeout(_timeout),
      http
          .get(Uri.parse('https://ve.dolarapi.com/v1/euros/oficial'))
          .timeout(_timeout),
      http
          .get(Uri.parse('https://ve.dolarapi.com/v1/dolares/paralelo'))
          .timeout(_timeout),
    ]);

    for (final res in respuestas) {
      if (res.statusCode != 200) {
        throw Exception('Error consultando API: ${res.statusCode}');
      }
    }

    final usdJson = jsonDecode(respuestas[0].body) as Map<String, dynamic>;
    final eurJson = jsonDecode(respuestas[1].body) as Map<String, dynamic>;
    final usdtJson = jsonDecode(respuestas[2].body) as Map<String, dynamic>;

    final double bcvUsd = (usdJson['promedio'] as num).toDouble();
    final double bcvEur = (eurJson['promedio'] as num).toDouble();
    final double usdt = (usdtJson['promedio'] as num).toDouble();

    final now = DateTime.now();
    final hora =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    // Guardar en almacenamiento compartido (SharedPreferences en Android / App Group UserDefaults en iOS)
    await Future.wait([
      HomeWidget.saveWidgetData<String>('bcv_usd', bcvUsd.toStringAsFixed(2)),
      HomeWidget.saveWidgetData<String>('bcv_eur', bcvEur.toStringAsFixed(2)),
      HomeWidget.saveWidgetData<String>('usdt', usdt.toStringAsFixed(2)),
      HomeWidget.saveWidgetData<String>('updated_at', hora),
    ]);

    // Avisar a Android / iOS que redibuje el widget
    await HomeWidget.updateWidget(
      androidName: androidWidgetName,
      qualifiedAndroidName: qualifiedAndroidName,
      iOSName: iosWidgetName,
    );

    return TasasData(
      bcvUsd: bcvUsd,
      bcvEur: bcvEur,
      usdt: usdt,
      updatedAt: hora,
    );
  }

  /// Solicita al launcher de Android fijar el widget en la pantalla de inicio.
  static Future<bool> fijarWidgetEnInicio() async {
    if (!Platform.isAndroid) return false;
    final supported = await HomeWidget.isRequestPinWidgetSupported() ?? false;
    if (!supported) return false;
    await HomeWidget.requestPinWidget(androidName: androidWidgetName);
    return true;
  }
}

/// Función obligatoria de nivel superior para tareas periódicas en segundo plano.
@pragma('vm:entry-point')
void tasasCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await TasasService.obtenerYActualizarWidget();
      return true;
    } catch (_) {
      return false;
    }
  });
}

/// Callback interactivo cuando el usuario toca el widget para refrescar en segundo plano.
@pragma('vm:entry-point')
Future<void> interactiveCallback(Uri? uri) async {
  if (uri?.host == 'refresh') {
    try {
      await TasasService.obtenerYActualizarWidget();
    } catch (_) {
      // Ignorar errores de red silenciosamente en segundo plano
    }
  }
}
