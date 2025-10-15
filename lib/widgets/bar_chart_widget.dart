// lib/widgets/bar_chart_widget.dart
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/stat.dart';

/// Widget que dibuja una gráfica de barras usando fl_chart.
/// Cada barra tiene un color aleatorio distinto.
/// Ajustado para versiones recientes de fl_chart donde `tooltipBgColor` ya no existe.
class SimpleBarChart extends StatefulWidget {
  final List<Stat> data;

  const SimpleBarChart({Key? key, required this.data}) : super(key: key);

  @override
  State<SimpleBarChart> createState() => _SimpleBarChartState();
}

class _SimpleBarChartState extends State<SimpleBarChart> {
  late final List<Color> barColors;

  @override
  void initState() {
    super.initState();
    // Generar colores aleatorios una sola vez (no cambian cada rebuild)
    barColors = _generateRandomColors(widget.data.length);
  }

  // Genera 'count' colores aleatorios y brillantes.
  List<Color> _generateRandomColors(int count) {
    final rnd = Random();
    return List.generate(count, (_) {
      final r = rnd.nextInt(156) + 60;
      final g = rnd.nextInt(156) + 60;
      final b = rnd.nextInt(156) + 60;
      return Color.fromARGB(255, r, g, b);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    if (data.isEmpty) {
      return const Center(child: Text('No hay datos'));
    }

    // Valor máximo para escalar el eje Y (20% de margen extra)
    final maxValue = data.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final maxY = (maxValue * 1.2).ceilToDouble();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: BarChart(
        BarChartData(
          maxY: maxY,
          // Configuración del tooltip para la versión actual de fl_chart:
          // usamos `getTooltipItem` para construir el contenido del tooltip
          // y `getTooltipColor` para definir el color de fondo del tooltip.
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              // Devuelve el contenido que aparecerá en el tooltip (texto + estilo)
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final idx = group.x.toInt();
                if (idx < 0 || idx >= data.length) return null;
                final label = data[idx].label;
                final value = data[idx].value;
                return BarTooltipItem(
                  '$label\n$value',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                );
              },
              // Define el color de fondo del tooltip (reemplaza tooltipBgColor)
              getTooltipColor: (barGroup) => Colors.black87,
              // Radio de esquina del tooltip (si la versión lo soporta)
              tooltipRoundedRadius: 8,
              // Margen (espacio) entre la barra y el tooltip
              tooltipMargin: 6,
              // Opcional: borde del tooltip
              tooltipBorder: BorderSide(color: Colors.black54, width: 0.5),
              // Si tu versión provee otras props (p. ej. direction), puedes ajustarlas aquí
            ),
          ),
          // Configuración de títulos (ejes)
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                reservedSize: 42,
                getTitlesWidget: (double value, TitleMeta meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) return const SizedBox.shrink();
                  final label = data[index].label;
                  final display = label.length > 8 ? '${label.substring(0, 6)}...' : label;
                  // SideTitleWidget funciona en versiones actuales para posicionar la etiqueta
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    space: 8,
                    child: Text(display, style: const TextStyle(fontSize: 12)),
                  );
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: false),
          // Creación de grupos de barras (una por cada datum)
          barGroups: List.generate(data.length, (index) {
            final val = data[index].value.toDouble();
            return BarChartGroupData(
              x: index,
              barsSpace: 4,
              barRods: [
                BarChartRodData(
                  toY: val,
                  width: 18,
                  borderRadius: BorderRadius.circular(6),
                  color: barColors[index],
                ),
              ],
            );
          }),
        ),
        swapAnimationDuration: const Duration(milliseconds: 400),
        swapAnimationCurve: Curves.easeInOut,
      ),
    );
  }
}
