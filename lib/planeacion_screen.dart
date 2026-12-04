import 'package:flutter/material.dart';
import 'main.dart';

class PlaneacionScreen extends StatefulWidget {
  final List<Map<String, dynamic>> movimientos;  

  const PlaneacionScreen({super.key, required this.movimientos});

  @override
  State<PlaneacionScreen> createState() => _PlaneacionScreenState();
}

class _PlaneacionScreenState extends State<PlaneacionScreen> {
  bool _cargando = true;
  List<Map<String, dynamic>> _presupuestos = [];
  List<Map<String, dynamic>> _metas = [];
  List<Map<String, dynamic>> _recurrentes = [];

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  Future<void> _cargarTodo() async {
    setState(() => _cargando = true);
    try {
      final uid = supabase.auth.currentUser!.id;
      final resPres = await supabase
          .from('presupuestos')
          .select()
          .eq('usuario_id', uid);
      final resMetas = await supabase
          .from('metas_ahorro')
          .select()
          .eq('usuario_id', uid)
          .order('fecha_limite');
      final resRec = await supabase
          .from('gastos_recurrentes')
          .select()
          .eq('usuario_id', uid)
          .order('dia_vencimiento');

      setState(() {
        _presupuestos = List<Map<String, dynamic>>.from(resPres);
        _metas = List<Map<String, dynamic>>.from(resMetas);
        _recurrentes = List<Map<String, dynamic>>.from(resRec);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  double _gastadoEnCategoria(String categoria) {
    return widget.movimientos
        .where((m) => m['es_ingreso'] == false && m['categoria'] == categoria)
        .fold(0.0, (sum, m) => sum + (m['monto'] as num).toDouble());
  }

  // Color semáforo: Verde (<70%), Ámbar (70%-95%), Rojo (>95%)
  Color _colorSemaforo(double porcentaje) {
    if (porcentaje >= 0.95) return const Color(0xFFD32F2F);
    if (porcentaje >= 0.70) return const Color(0xFFED6C02);
    return const Color(0xFF2E7D32);
  }

  // ---------------- MODALES PARA AGREGAR ----------------

  void _modalNuevoPresupuesto() {
    String categoria = categoriasDisponibles.first.nombre;
    final limiteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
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
                'Presupuesto por categoría',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: categoria,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surfaceGray,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: categoriasDisponibles
                    .map((c) => DropdownMenuItem(
                          value: c.nombre,
                          child: Text(c.nombre),
                        ))
                    .toList(),
                onChanged: (v) => setModalState(() => categoria = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: limiteCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Límite mensual',
                  prefixText: '\$ ',
                  filled: true,
                  fillColor: AppColors.surfaceGray,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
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
                onPressed: () async {
                  final limite = double.tryParse(limiteCtrl.text.trim());
                  if (limite == null || limite <= 0) return;

                  await supabase.from('presupuestos').upsert({
                    'usuario_id': supabase.auth.currentUser!.id,
                    'categoria': categoria,
                    'limite_mensual': limite,
                  }, onConflict: 'usuario_id,categoria');

                  if (context.mounted) Navigator.pop(context);
                  _cargarTodo();
                },
                child: const Text('Guardar presupuesto'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _modalNuevaMeta() {
    final tituloCtrl = TextEditingController();
    final objetivoCtrl = TextEditingController();
    final actualCtrl = TextEditingController(text: '0');
    DateTime fechaLimite = DateTime.now().add(const Duration(days: 90));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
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
                'Nueva meta de ahorro',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: tituloCtrl,
                decoration: InputDecoration(
                  labelText: 'Ej. Viaje a Cartagena',
                  filled: true,
                  fillColor: AppColors.surfaceGray,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: objetivoCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Monto objetivo',
                  prefixText: '\$ ',
                  filled: true,
                  fillColor: AppColors.surfaceGray,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: actualCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Ahorro inicial (opcional)',
                  prefixText: '\$ ',
                  filled: true,
                  fillColor: AppColors.surfaceGray,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                tileColor: AppColors.surfaceGray,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                title: const Text('Fecha límite'),
                trailing: Text(
                  '${fechaLimite.day}/${fechaLimite.month}/${fechaLimite.year}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () async {
                  final elegida = await showDatePicker(
                    context: context,
                    initialDate: fechaLimite,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (elegida != null) {
                    setModalState(() => fechaLimite = elegida);
                  }
                },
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
                onPressed: () async {
                  final titulo = tituloCtrl.text.trim();
                  final objetivo = double.tryParse(objetivoCtrl.text.trim());
                  final actual = double.tryParse(actualCtrl.text.trim()) ?? 0;
                  if (titulo.isEmpty || objetivo == null || objetivo <= 0) return;

                  await supabase.from('metas_ahorro').insert({
                    'usuario_id': supabase.auth.currentUser!.id,
                    'titulo': titulo,
                    'monto_objetivo': objetivo,
                    'monto_actual': actual,
                    'fecha_limite': fechaLimite.toIso8601String().split('T')[0],
                  });

                  if (context.mounted) Navigator.pop(context);
                  _cargarTodo();
                },
                child: const Text('Crear meta'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _modalAbonarMeta(Map<String, dynamic> meta) {
    final abonoCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Abonar a ${meta['titulo']}'),
        content: TextField(
          controller: abonoCtrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Monto a sumar',
            prefixText: '\$ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primaryRed),
            onPressed: () async {
              final abono = double.tryParse(abonoCtrl.text.trim()) ?? 0;
              if (abono <= 0) return;
              final nuevoTotal =
                  (meta['monto_actual'] as num).toDouble() + abono;

              await supabase
                  .from('metas_ahorro')
                  .update({'monto_actual': nuevoTotal})
                  .eq('id', meta['id']);

              if (context.mounted) Navigator.pop(context);
              _cargarTodo();
            },
            child: const Text('Abonar'),
          ),
        ],
      ),
    );
  }

  void _modalNuevoRecurrente() {
    final tituloCtrl = TextEditingController();
    final montoCtrl = TextEditingController();
    final diaCtrl = TextEditingController(text: '1');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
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
              'Nuevo gasto recurrente',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: tituloCtrl,
              decoration: InputDecoration(
                labelText: 'Ej. Arriendo, Netflix, Internet',
                filled: true,
                fillColor: AppColors.surfaceGray,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: montoCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Monto mensual',
                prefixText: '\$ ',
                filled: true,
                fillColor: AppColors.surfaceGray,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: diaCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Día de vencimiento (1 al 31)',
                filled: true,
                fillColor: AppColors.surfaceGray,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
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
              onPressed: () async {
                final titulo = tituloCtrl.text.trim();
                final monto = double.tryParse(montoCtrl.text.trim());
                final dia = int.tryParse(diaCtrl.text.trim());
                if (titulo.isEmpty ||
                    monto == null ||
                    monto <= 0 ||
                    dia == null ||
                    dia < 1 ||
                    dia > 31) {
                  return;
                }

                await supabase.from('gastos_recurrentes').insert({
                  'usuario_id': supabase.auth.currentUser!.id,
                  'titulo': titulo,
                  'monto': monto,
                  'dia_vencimiento': dia,
                });

                if (context.mounted) Navigator.pop(context);
                _cargarTodo();
              },
              child: const Text('Guardar recurrente'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- VISTAS DE LAS 3 PESTAÑAS ----------------

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Planeación'),
          backgroundColor: AppColors.primaryRed,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Presupuestos'),
              Tab(text: 'Metas'),
              Tab(text: 'Recurrentes'),
            ],
          ),
        ),
        body: _cargando
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryRed),
              )
            : TabBarView(
                children: [
                  _vistaPresupuestos(),
                  _vistaMetas(),
                  _vistaRecurrentes(),
                ],
              ),
      ),
    );
  }

  Widget _vistaPresupuestos() {
    return Scaffold(
      body: _presupuestos.isEmpty
          ? const Center(
              child: Text(
                'Crea límites por categoría para ver tu semáforo.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _presupuestos.length,
              itemBuilder: (context, index) {
                final p = _presupuestos[index];
                final cat = p['categoria'] as String;
                final limite = (p['limite_mensual'] as num).toDouble();
                final gastado = _gastadoEnCategoria(cat);
                final progreso = (gastado / limite).clamp(0.0, 1.0);
                final color = _colorSemaforo(gastado / limite);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceGray,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            cat,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${((gastado / limite) * 100).round()}%',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progreso,
                          minHeight: 10,
                          backgroundColor: Colors.grey.shade300,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${formatearPesos(gastado)} de ${formatearPesos(limite)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
        onPressed: _modalNuevoPresupuesto,
        icon: const Icon(Icons.add),
        label: const Text('Presupuesto'),
      ),
    );
  }

  Widget _vistaMetas() {
    return Scaffold(
      body: _metas.isEmpty
          ? const Center(
              child: Text(
                'Crea tu primera meta de ahorro (ej. Viaje a Cartagena).',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _metas.length,
              itemBuilder: (context, index) {
                final m = _metas[index];
                final objetivo = (m['monto_objetivo'] as num).toDouble();
                final actual = (m['monto_actual'] as num).toDouble();
                final faltante = (objetivo - actual).clamp(0.0, objetivo);
                final fecha = DateTime.parse(m['fecha_limite']);
                final diasRestantes =
                    fecha.difference(DateTime.now()).inDays.clamp(1, 36500);
                final semanas = (diasRestantes / 7).ceil();
                final cuotaSemanal = faltante / semanas;
                final progreso = (actual / objetivo).clamp(0.0, 1.0);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceGray,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              m['titulo'],
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _modalAbonarMeta(m),
                            child: const Text(
                              '+ Abonar',
                              style: TextStyle(color: AppColors.primaryRed),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: progreso,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                        backgroundColor: Colors.grey.shade300,
                        color: AppColors.primaryRed,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${formatearPesos(actual)} / ${formatearPesos(objetivo)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        faltante <= 0
                            ? '¡Meta cumplida!'
                            : 'Apartar ${formatearPesos(cuotaSemanal)} / semana ($semanas sem. restantes)',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
        onPressed: _modalNuevaMeta,
        icon: const Icon(Icons.savings_outlined),
        label: const Text('Nueva meta'),
      ),
    );
  }

  Widget _vistaRecurrentes() {
    final hoyDia = DateTime.now().day;

    return Scaffold(
      body: _recurrentes.isEmpty
          ? const Center(
              child: Text(
                'Registra arriendo, suscripciones o servicios mensuales.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _recurrentes.length,
              itemBuilder: (context, index) {
                final r = _recurrentes[index];
                final dia = r['dia_vencimiento'] as int;
                final monto = (r['monto'] as num).toDouble();
                final diff = dia - hoyDia;
                final vencePronto = diff >= 0 && diff <= 3;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: vencePronto
                        ? AppColors.primaryRed.withValues(alpha: 0.1)
                        : AppColors.surfaceGray,
                    borderRadius: BorderRadius.circular(16),
                    border: vencePronto
                        ? Border.all(color: AppColors.primaryRed)
                        : null,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: vencePronto
                          ? AppColors.primaryRed
                          : Colors.white,
                      child: Icon(
                        Icons.event_repeat,
                        color: vencePronto
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                    ),
                    title: Text(
                      r['titulo'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      vencePronto
                          ? 'Vence pronto: día $dia de cada mes'
                          : 'Vence el día $dia de cada mes',
                      style: TextStyle(
                        color: vencePronto
                            ? AppColors.primaryRed
                            : AppColors.textSecondary,
                        fontWeight:
                            vencePronto ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    trailing: Text(
                      formatearPesos(monto),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
        onPressed: _modalNuevoRecurrente,
        icon: const Icon(Icons.add),
        label: const Text('Recurrente'),
      ),
    );
  }
}