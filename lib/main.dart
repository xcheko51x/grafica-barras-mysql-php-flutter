// lib/main.dart
import 'package:flutter/material.dart';
import 'package:grafica_barras_mysql_php_flutter_ejemplo/services/api_services.dart';
import 'models/stat.dart';
import 'widgets/bar_chart_widget.dart';

void main() {
  runApp(const MyApp());
}

/// App principal
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gráfica de Barras (Node -> MySQL)',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const StatsPage(),
    );
  }
}

/// Página principal que consume la API y muestra la gráfica
class StatsPage extends StatefulWidget {
  const StatsPage({Key? key}) : super(key: key);

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  final ApiService _api = ApiService();
  late Future<List<Stat>> _futureStats;

  @override
  void initState() {
    super.initState();
    _futureStats = _api.fetchStats();
  }

  // Forzar recarga de datos
  Future<void> _refresh() async {
    setState(() {
      _futureStats = _api.fetchStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gráfica de Barras (Node + MySQL)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
            tooltip: 'Actualizar datos',
          ),
        ],
      ),
      body: FutureBuilder<List<Stat>>(
        future: _futureStats,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Mientras carga, indicador
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            // Mostrar error
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            // Sin datos
            return const Center(child: Text('No hay datos para mostrar'));
          } else {
            // Cuando hay datos, mostrar gráfica
            final stats = snapshot.data!;
            return Column(
              children: [
                // Gráfica expandida para ocupar el espacio disponible
                Expanded(child: SimpleBarChart(data: stats)),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('Última actualización: ${DateTime.now()}'),
                )
              ],
            );
          }
        },
      ),
    );
  }
}
