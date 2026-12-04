import 'package:flutter/material.dart';

void main() {
  runApp(const FapecApp());
}

// Paleta estilo Nu Bank en rojo neutro, blanco y negro carbón
class AppColors {
  static const Color primaryRed = Color(0xFFC84B4B);
  static const Color darkRed = Color(0xFFA63A3A);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceGray = Color(0xFFF5F5F7);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6E6E73);
  static const Color greenOk = Color(0xFF2E7D32);
  static const Color amberWarn = Color(0xFFED6C02);
}

class FapecApp extends StatelessWidget {
  const FapecApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FAPEC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryRed,
          primary: AppColors.primaryRed,
          surface: AppColors.background,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class CategoriaGasto {
  final String nombre;
  final IconData icono;

  const CategoriaGasto(this.nombre, this.icono);
}

const List<CategoriaGasto> categoriasDisponibles = [
  CategoriaGasto('Comida', Icons.restaurant_outlined),
  CategoriaGasto('Transporte', Icons.directions_bus_outlined),
  CategoriaGasto('Ocio', Icons.movie_outlined),
  CategoriaGasto('Mercado', Icons.shopping_cart_outlined),
  CategoriaGasto('Salud', Icons.medical_services_outlined),
  CategoriaGasto('Otros', Icons.category_outlined),
];

class Movimiento {
  final String id;
  final String categoria;
  final IconData icono;
  final double monto;
  final String nota;
  final bool esIngreso;
  final DateTime fecha;

  Movimiento({
    required this.id,
    required this.categoria,
    required this.icono,
    required this.monto,
    required this.nota,
    required this.esIngreso,
    required this.fecha,
  });
}

// Formatea números a estilo peso colombiano: 150000 -> $ 150.000
String formatearPesos(double valor) {
  final negativo = valor < 0;
  final entero = valor.abs().round().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < entero.length; i++) {
    final posDesdeDerecha = entero.length - i;
    buffer.write(entero[i]);
    if (posDesdeDerecha > 1 && posDesdeDerecha % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${negativo ? '-' : ''}\$ ${buffer.toString()}';
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _ocultarSaldos = false;

  // Parámetros mensuales para calcular "Disponible hoy"
  double _ingresosMes = 2500000;
  double _gastosFijosMes = 1100000;
  double _ahorroPlaneadoMes = 400000;

  final List<Movimiento> _movimientos = [];

  int get _diasRestantesMes {
    final ahora = DateTime.now();
    final ultimoDiaMes = DateTime(ahora.year, ahora.month + 1, 0).day;
    return (ultimoDiaMes - ahora.day) + 1; // Incluye hoy
  }

  double get _gastosVariablesMes => _movimientos
      .where((m) => !m.esIngreso)
      .fold(0.0, (sum, m) => sum + m.monto);

  double get _ingresosExtraMes => _movimientos
      .where((m) => m.esIngreso)
      .fold(0.0, (sum, m) => sum + m.monto);

  double get _bolsaLibreMes =>
      (_ingresosMes + _ingresosExtraMes) -
      _gastosFijosMes -
      _ahorroPlaneadoMes -
      _gastosVariablesMes;

  double get _disponibleHoy {
    if (_diasRestantesMes <= 0) return 0;
    return _bolsaLibreMes / _diasRestantesMes;
  }

  // Modal de registro rápido en < 5 segundos
  void _abrirRegistroRapido({bool esIngreso = false}) {
    final montoController = TextEditingController();
    final notaController = TextEditingController();
    CategoriaGasto categoriaSeleccionada = categoriasDisponibles.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    esIngreso ? 'Registrar ingreso extra' : 'Gasto rápido',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: montoController,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      prefixText: '\$ ',
                      hintText: '0',
                      border: InputBorder.none,
                    ),
                  ),
                  const Divider(),
                  if (!esIngreso) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Categoría (un toque)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categoriasDisponibles.map((cat) {
                        final seleccionada =
                            cat.nombre == categoriaSeleccionada.nombre;
                        return ChoiceChip(
                          label: Text(cat.nombre),
                          avatar: Icon(
                            cat.icono,
                            size: 18,
                            color: seleccionada
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                          selected: seleccionada,
                          selectedColor: AppColors.primaryRed,
                          backgroundColor: AppColors.surfaceGray,
                          labelStyle: TextStyle(
                            color: seleccionada
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide.none,
                          ),
                          onSelected: (_) {
                            setModalState(() => categoriaSeleccionada = cat);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextField(
                    controller: notaController,
                    decoration: InputDecoration(
                      hintText: 'Nota opcional (ej. Café, Uber...)',
                      filled: true,
                      fillColor: AppColors.surfaceGray,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {
                      final textoLimpio = montoController.text
                          .replaceAll('.', '')
                          .replaceAll(',', '')
                          .trim();
                      final monto = double.tryParse(textoLimpio);

                      if (monto != null && monto > 0) {
                        setState(() {
                          _movimientos.insert(
                            0,
                            Movimiento(
                              id: DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString(),
                              categoria: esIngreso
                                  ? 'Ingreso extra'
                                  : categoriaSeleccionada.nombre,
                              icono: esIngreso
                                  ? Icons.arrow_upward
                                  : categoriaSeleccionada.icono,
                              monto: monto,
                              nota: notaController.text.trim(),
                              esIngreso: esIngreso,
                              fecha: DateTime.now(),
                            ),
                          );
                        });
                        Navigator.pop(context);
                      }
                    },
                    child: Text(
                      esIngreso ? 'Guardar ingreso' : 'Registrar gasto',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Modal para ajustar ingresos, gastos fijos y ahorro del mes
  void _abrirConfiguracionMes() {
    final ingCtrl = TextEditingController(text: _ingresosMes.round().toString());
    final fijosCtrl =
        TextEditingController(text: _gastosFijosMes.round().toString());
    final ahorroCtrl =
        TextEditingController(text: _ahorroPlaneadoMes.round().toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Configurar tu mes',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Con estos datos calculamos cuánto tienes disponible hoy.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 18),
              _campoNumero('Ingresos mensuales', ingCtrl),
              const SizedBox(height: 12),
              _campoNumero('Gastos fijos (arriendo, servicios)', fijosCtrl),
              const SizedBox(height: 12),
              _campoNumero('Ahorro planeado del mes', ahorroCtrl),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _ingresosMes = double.tryParse(ingCtrl.text) ?? _ingresosMes;
                    _gastosFijosMes =
                        double.tryParse(fijosCtrl.text) ?? _gastosFijosMes;
                    _ahorroPlaneadoMes =
                        double.tryParse(ahorroCtrl.text) ?? _ahorroPlaneadoMes;
                  });
                  Navigator.pop(context);
                },
                child: const Text(
                  'Actualizar cálculo',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _campoNumero(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixText: '\$ ',
        filled: true,
        fillColor: AppColors.surfaceGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _botonAccionCircular({
    required IconData icono,
    required String etiqueta,
    required VoidCallback onTap,
    bool destacado = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 82,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: destacado ? AppColors.primaryRed : AppColors.surfaceGray,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icono,
                color: destacado ? Colors.white : AppColors.textPrimary,
                size: 26,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              etiqueta,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saldoNegativo = _disponibleHoy < 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Cabecera estilo Nu Bank en rojo neutro
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.primaryRed,
              padding: const EdgeInsets.only(
                top: 48,
                left: 24,
                right: 24,
                bottom: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        child: const Icon(
                          Icons.person_outline,
                          color: Colors.white,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => setState(
                                () => _ocultarSaldos = !_ocultarSaldos),
                            icon: Icon(
                              _ocultarSaldos
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            onPressed: _abrirConfiguracionMes,
                            icon: const Icon(
                              Icons.tune_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Hola, Juan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bloque principal: "Disponible hoy"
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Disponible hoy',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '$_diasRestantesMes días restantes',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _ocultarSaldos
                        ? '••••••'
                        : formatearPesos(_disponibleHoy),
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                      color: saldoNegativo
                          ? AppColors.darkRed
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _ocultarSaldos
                        ? 'Bolsa libre del mes oculta'
                        : 'Bolsa libre del mes: ${formatearPesos(_bolsaLibreMes)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Botones circulares de acción rápida (estilo Nu)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _botonAccionCircular(
                      icono: Icons.bolt,
                      etiqueta: 'Gasto rápido',
                      destacado: true,
                      onTap: () => _abrirRegistroRapido(esIngreso: false),
                    ),
                    const SizedBox(width: 12),
                    _botonAccionCircular(
                      icono: Icons.add,
                      etiqueta: 'Ingreso',
                      onTap: () => _abrirRegistroRapido(esIngreso: true),
                    ),
                    const SizedBox(width: 12),
                    _botonAccionCircular(
                      icono: Icons.tune,
                      etiqueta: 'Mi mes',
                      onTap: _abrirConfiguracionMes,
                    ),
                    const SizedBox(width: 12),
                    _botonAccionCircular(
                      icono: Icons.savings_outlined,
                      etiqueta: 'Metas',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Metas de ahorro llega en la Fase 3'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Tarjeta resumen del mes
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceGray,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _miniDato('Fijos', _gastosFijosMes),
                    _miniDato('Ahorro', _ahorroPlaneadoMes),
                    _miniDato('Gastado hoy/mes', _gastosVariablesMes),
                  ],
                ),
              ),
            ),
          ),

          // Título de movimientos
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 28, 24, 12),
              child: Text(
                'Movimientos recientes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),

          // Lista de movimientos
          _movimientos.isEmpty
              ? const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Center(
                      child: Text(
                        'Toca "Gasto rápido" para registrar tu primer movimiento.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final mov = _movimientos[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 4,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.surfaceGray,
                          child: Icon(
                            mov.icono,
                            color: mov.esIngreso
                                ? AppColors.greenOk
                                : AppColors.textPrimary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          mov.categoria,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          mov.nota.isNotEmpty
                              ? mov.nota
                              : '${mov.fecha.day}/${mov.fecha.month} • ${mov.fecha.hour}:${mov.fecha.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        trailing: Text(
                          _ocultarSaldos
                              ? '••••'
                              : '${mov.esIngreso ? '+' : '-'} ${formatearPesos(mov.monto)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: mov.esIngreso
                                ? AppColors.greenOk
                                : AppColors.textPrimary,
                          ),
                        ),
                      );
                    },
                    childCount: _movimientos.length,
                  ),
                ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _miniDato(String titulo, double valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _ocultarSaldos ? '••••' : formatearPesos(valor),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}