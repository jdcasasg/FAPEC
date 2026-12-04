import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'main.dart';

typedef Mapa = Map<String, dynamic>;

class ResumenScreen extends StatelessWidget {
  final List<Mapa> movimientos;
  final double ingresosMes;
  final double gastosFijosMes;
  final double ahorroPlaneadoMes;

  const ResumenScreen({
    super.key,
    required this.movimientos,
    required this.ingresosMes,
    required this.gastosFijosMes,
    required this.ahorroPlaneadoMes,
  });

  static const List<Color> _coloresGrafico = [
    Color(0xFFC84B4B), // Rojo neutro principal
    Color(0xFF2D2D2D), // Negro carbón
    Color(0xFFE07A5F), // Terracota suave
    Color(0xFF8D99AE), // Gris azulado neutro
    Color(0xFFD4A373), // Arena cálido
    Color(0xFF5C6B73), // Gris pizarra
  ];

  @override
  Widget build(BuildContext context) {
    final ahora = DateTime.now();
    final mesAnterior = DateTime(ahora.year, ahora.month - 1, 1);
    final diasEnMes = DateTime(ahora.year, ahora.month + 1, 0).day;

    // Filtrar gastos del mes actual y del mes anterior
    final gastosMesActual = <Mapa>[];
    final gastosMesAnterior = <Mapa>[];

    for (final m in movimientos) {
      if (m['es_ingreso'] == true) continue;
      final fecha = DateTime.parse(m['fecha'].toString()).toLocal();
      if (fecha.year == ahora.year && fecha.month == ahora.month) {
        gastosMesActual.add(m);
      } else if (fecha.year == mesAnterior.year &&
          fecha.month == mesAnterior.month) {
        gastosMesAnterior.add(m);
      }
    }

    final totalActual = gastosMesActual.fold<double>(
      0,
      (sum, m) => sum + (m['monto'] as num).toDouble(),
    );
    final totalAnterior = gastosMesAnterior.fold<double>(
      0,
      (sum, m) => sum + (m['monto'] as num).toDouble(),
    );

    // Agrupar gastos del mes actual por categoría
    final porCategoria = <String, double>{};
    for (final m in gastosMesActual) {
      final cat = (m['categoria'] ?? 'Otros').toString();
      final monto = (m['monto'] as num).toDouble();
      porCategoria[cat] = (porCategoria[cat] ?? 0) + monto;
    }
    final categoriasOrdenadas = porCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Calcular racha de días consecutivos dentro del presupuesto diario
    final bolsaMensual =
        (ingresosMes - gastosFijosMes - ahorroPlaneadoMes).clamp(0.0, double.infinity);
    final limiteDiario = diasEnMes > 0 ? bolsaMensual / diasEnMes : 0.0;

    final gastosPorDia = <int, double>{};
    for (final m in gastosMesActual) {
      final dia = DateTime.parse(m['fecha'].toString()).toLocal().day;
      gastosPorDia[dia] =
          (gastosPorDia[dia] ?? 0) + (m['monto'] as num).toDouble();
    }

    int rachaDias = 0;
    if (limiteDiario > 0) {
      for (int dia = ahora.day; dia >= 1; dia--) {
        final gastoDia = gastosPorDia[dia] ?? 0.0;
        if (gastoDia <= limiteDiario) {
          rachaDias++;
        } else {
          break;
        }
      }
    }

    // Cálculo de comparación porcentual
    String textoComparacion = 'Primer mes con registros';
    Color colorComparacion = AppColors.textSecondary;
    if (totalAnterior > 0) {
      final diff = ((totalActual - totalAnterior) / totalAnterior) * 100;
      if (diff <= 0) {
        textoComparacion = '${diff.abs().round()}% menos que el mes pasado';
        colorComparacion = AppColors.greenOk;
      } else {
        textoComparacion = '${diff.round()}% más que el mes pasado';
        colorComparacion = AppColors.primaryRed;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen mensual'),
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 1. Tarjeta de Racha
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primaryRed,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_fire_department,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$rachaDias ${rachaDias == 1 ? 'día' : 'días'} en racha',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        limiteDiario > 0
                            ? 'Dentro de tu límite diario (${formatearPesos(limiteDiario)}/día)'
                            : 'Configura "Mi mes" para activar tu racha diaria',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 2. Comparativa con el mes anterior
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceGray,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Comparativa mensual',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Este mes',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatearPesos(totalActual),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mes anterior',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatearPesos(totalAnterior),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  textoComparacion,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colorComparacion,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 3. Gráfico de gastos por categoría
          const Text(
            'En qué gastaste este mes',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),

          if (categoriasOrdenadas.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.surfaceGray,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Center(
                child: Text(
                  'Registra gastos este mes para ver tu gráfico.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else ...[
            Center(
              child: SizedBox(
                width: 210,
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(210, 210),
                      painter: _DonutChartPainter(
                        valores: categoriasOrdenadas.map((e) => e.value).toList(),
                        colores: _coloresGrafico,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          formatearPesos(totalActual),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ...List.generate(categoriasOrdenadas.length, (i) {
              final entry = categoriasOrdenadas[i];
              final pct = totalActual > 0
                  ? ((entry.value / totalActual) * 100).round()
                  : 0;
              final color = _coloresGrafico[i % _coloresGrafico.length];

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceGray,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '$pct%  •  ',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      formatearPesos(entry.value),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<double> valores;
  final List<Color> colores;

  _DonutChartPainter({required this.valores, required this.colores});

  @override
  void paint(Canvas canvas, Size size) {
    final total = valores.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return;

    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2 - 14,
    );

    double anguloInicio = -math.pi / 2;
    for (int i = 0; i < valores.length; i++) {
      final barrido = (valores[i] / total) * 2 * math.pi;
      final paint = Paint()
        ..color = colores[i % colores.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 26
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect, anguloInicio, barrido, false, paint);
      anguloInicio += barrido;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}