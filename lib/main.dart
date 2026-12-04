import 'dart:io';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:workmanager/workmanager.dart';
import 'services/tasas_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Permite refrescar las tasas en segundo plano desde el widget
  await HomeWidget.registerInteractivityCallback(interactiveCallback);

  // Inicializa la actualización automática en segundo plano (cada 30 min)
  try {
    await Workmanager().initialize(tasasCallbackDispatcher);
    await Workmanager().registerPeriodicTask(
      'tasas_periodic_id',
      TasasService.taskName,
      frequency: const Duration(minutes: 30),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  } catch (_) {
    // En simulador iOS o dispositivos sin BGTaskScheduler configurado, no bloquear el arranque
  }

  runApp(const TasasApp());
}

class TasasApp extends StatelessWidget {
  const TasasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tasas al Cambio',
      theme: ThemeData.dark(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TasasData? _tasas;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarTasas();
  }

  Future<void> _cargarTasas() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final data = await TasasService.obtenerYActualizarWidget();
      if (!mounted) return;
      setState(() => _tasas = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'No se pudieron obtener las tasas.\n$e');
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  Future<void> _agregarWidget() async {
    final solicitado = await TasasService.fijarWidgetEnInicio();
    if (!mounted) return;
    if (!solicitado) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tu launcher no permite fijar widgets desde la app. Agrégalo manualmente desde la pantalla de inicio.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasas del Día'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargando ? null : _cargarTasas,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _cargando
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!, textAlign: TextAlign.center))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TasaCard(
                        titulo: 'Dólar BCV',
                        valor: _tasas!.bcvUsd,
                        color: Colors.greenAccent,
                      ),
                      const SizedBox(height: 12),
                      _TasaCard(
                        titulo: 'Euro BCV',
                        valor: _tasas!.bcvEur,
                        color: Colors.lightBlueAccent,
                      ),
                      const SizedBox(height: 12),
                      _TasaCard(
                        titulo: 'USDT / Paralelo',
                        valor: _tasas!.usdt,
                        color: Colors.amberAccent,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Última actualización: ${_tasas!.updatedAt} (Widget sincronizado)',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      if (Platform.isAndroid)
                        FilledButton.icon(
                          onPressed: _agregarWidget,
                          icon: const Icon(Icons.widgets_outlined),
                          label: const Text('Agregar widget a pantalla de inicio'),
                        )
                      else
                        const Text(
                          'Para añadir el widget en iOS: mantén presionada la pantalla de inicio, toca "+" y busca "Tasas VE".',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                    ],
                  ),
      ),
    );
  }
}

class _TasaCard extends StatelessWidget {
  final String titulo;
  final double valor;
  final Color color;

  const _TasaCard({
    required this.titulo,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(titulo, style: const TextStyle(fontSize: 18)),
            Text(
              'Bs. ${valor.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
