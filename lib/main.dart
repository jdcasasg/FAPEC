import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'planeacion_screen.dart';
import 'resumen_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // PEGA AQUÍ TUS LLAVES DE SUPABASE
  await Supabase.initialize(
    url: 'https://tjiuizjfewftrrwajyvf.supabase.co',
    anonKey: 'sb_publishable_o4N94yBrA-ScwVYYKzejqw_6RBL6JPK',
  );

  runApp(const FapecApp());
}

final supabase = Supabase.instance.client;

class AppColors {
  static const Color primaryRed = Color(0xFFC84B4B);
  static const Color darkRed = Color(0xFFA63A3A);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceGray = Color(0xFFF5F5F7);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6E6E73);
  static const Color greenOk = Color(0xFF2E7D32);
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
      home: const AuthGate(),
    );
  }
}

// Decide si mostrar Login o la pantalla principal según la sesión activa
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? supabase.auth.currentSession;
        if (session != null) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}

// ==========================================
// PANTALLA DE LOGIN Y REGISTRO
// ==========================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nombreCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _esRegistro = false;
  bool _cargando = false;

  Future<void> _enviar() async {
    final correo = _correoCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final nombre = _nombreCtrl.text.trim();

    if (correo.isEmpty || pass.length < 6) {
      _mostrarMensaje('Ingresa un correo válido y una contraseña de mínimo 6 caracteres.');
      return;
    }
    if (_esRegistro && nombre.isEmpty) {
      _mostrarMensaje('Ingresa tu nombre para crear la cuenta.');
      return;
    }

    setState(() => _cargando = true);
    try {
      if (_esRegistro) {
        await supabase.auth.signUp(
          email: correo,
          password: pass,
          data: {'nombre': nombre},
        );
        _mostrarMensaje('Cuenta creada. ¡Bienvenido a FAPEC!');
      } else {
        await supabase.auth.signInWithPassword(
          email: correo,
          password: pass,
        );
      }
    } on AuthException catch (e) {
      _mostrarMensaje(e.message);
    } catch (e) {
      _mostrarMensaje('Error inesperado: $e');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrarMensaje(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 56,
                  color: AppColors.primaryRed,
                ),
                const SizedBox(height: 12),
                const Text(
                  'FAPEC',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _esRegistro
                      ? 'Crea tu cuenta financiera personal'
                      : 'Inicia sesión para ver tu disponible hoy',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 32),
                if (_esRegistro) ...[
                  _campoTexto(_nombreCtrl, 'Nombre completo', Icons.person_outline),
                  const SizedBox(height: 14),
                ],
                _campoTexto(_correoCtrl, 'Correo electrónico', Icons.email_outlined),
                const SizedBox(height: 14),
                _campoTexto(
                  _passCtrl,
                  'Contraseña',
                  Icons.lock_outline,
                  oculto: true,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryRed,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _cargando ? null : _enviar,
                  child: _cargando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          _esRegistro ? 'Crear cuenta' : 'Ingresar',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => setState(() => _esRegistro = !_esRegistro),
                  child: Text(
                    _esRegistro
                        ? '¿Ya tienes cuenta? Inicia sesión'
                        : '¿No tienes cuenta? Regístrate aquí',
                    style: const TextStyle(color: AppColors.primaryRed),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _campoTexto(
    TextEditingController ctrl,
    String hint,
    IconData icono, {
    bool oculto = false,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: oculto,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icono, color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.surfaceGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// ==========================================
// MODELOS Y UTILIDADES
// ==========================================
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

IconData iconoPorCategoria(String nombre, bool esIngreso) {
  if (esIngreso) return Icons.arrow_upward;
  for (final c in categoriasDisponibles) {
    if (c.nombre == nombre) return c.icono;
  }
  return Icons.category_outlined;
}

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

// ==========================================
// PANTALLA PRINCIPAL (CONECTADA A SUPABASE)
// ==========================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _cargando = true;
  bool _ocultarSaldos = false;

  String _nombreUsuario = 'Usuario';
  String _rol = 'usuario';
  bool _cuentaActiva = true;

  double _ingresosMes = 0;
  double _gastosFijosMes = 0;
  double _ahorroPlaneadoMes = 0;

  List<Map<String, dynamic>> _movimientos = [];

  @override
  void initState() {
    super.initState();
    _cargarDatosUsuario();
  }

  Future<void> _cargarDatosUsuario() async {
    setState(() => _cargando = true);
    try {
      final userId = supabase.auth.currentUser!.id;

      final perfil = await supabase
          .from('perfiles')
          .select()
          .eq('id', userId)
          .single();

      final movs = await supabase
          .from('movimientos')
          .select()
          .eq('usuario_id', userId)
          .order('fecha', ascending: false);

      setState(() {
        _nombreUsuario = perfil['nombre'] ?? 'Usuario';
        _rol = perfil['rol'] ?? 'usuario';
        _cuentaActiva = perfil['activo'] ?? true;
        _ingresosMes = (perfil['ingresos_mes'] as num).toDouble();
        _gastosFijosMes = (perfil['gastos_fijos_mes'] as num).toDouble();
        _ahorroPlaneadoMes = (perfil['ahorro_planeado_mes'] as num).toDouble();
        _movimientos = List<Map<String, dynamic>>.from(movs);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cargando datos: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  int get _diasRestantesMes {
    final ahora = DateTime.now();
    final ultimoDiaMes = DateTime(ahora.year, ahora.month + 1, 0).day;
    return (ultimoDiaMes - ahora.day) + 1;
  }

  double get _gastosVariablesMes => _movimientos
      .where((m) => m['es_ingreso'] == false)
      .fold(0.0, (sum, m) => sum + (m['monto'] as num).toDouble());

  double get _ingresosExtraMes => _movimientos
      .where((m) => m['es_ingreso'] == true)
      .fold(0.0, (sum, m) => sum + (m['monto'] as num).toDouble());

  double get _bolsaLibreMes =>
      (_ingresosMes + _ingresosExtraMes) -
      _gastosFijosMes -
      _ahorroPlaneadoMes -
      _gastosVariablesMes;

  double get _disponibleHoy =>
      _diasRestantesMes > 0 ? _bolsaLibreMes / _diasRestantesMes : 0;

  void _abrirRegistroRapido({bool esIngreso = false}) {
    final montoCtrl = TextEditingController();
    final notaCtrl = TextEditingController();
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
                  Text(
                    esIngreso ? 'Registrar ingreso extra' : 'Gasto rápido',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: montoCtrl,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      prefixText: '\$ ',
                      hintText: '0',
                      border: InputBorder.none,
                    ),
                  ),
                  const Divider(),
                  if (!esIngreso) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categoriasDisponibles.map((cat) {
                        final sel = cat.nombre == categoriaSeleccionada.nombre;
                        return ChoiceChip(
                          label: Text(cat.nombre),
                          avatar: Icon(
                            cat.icono,
                            size: 18,
                            color: sel ? Colors.white : AppColors.textPrimary,
                          ),
                          selected: sel,
                          selectedColor: AppColors.primaryRed,
                          backgroundColor: AppColors.surfaceGray,
                          labelStyle: TextStyle(
                            color: sel ? Colors.white : AppColors.textPrimary,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide.none,
                          ),
                          onSelected: (_) =>
                              setModalState(() => categoriaSeleccionada = cat),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: notaCtrl,
                    decoration: InputDecoration(
                      hintText: 'Nota opcional',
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
                      final monto = double.tryParse(
                        montoCtrl.text.replaceAll('.', '').trim(),
                      );
                      if (monto == null || monto <= 0) return;

                      final userId = supabase.auth.currentUser!.id;
                      await supabase.from('movimientos').insert({
                        'usuario_id': userId,
                        'categoria': esIngreso
                            ? 'Ingreso extra'
                            : categoriaSeleccionada.nombre,
                        'monto': monto,
                        'nota': notaCtrl.text.trim(),
                        'es_ingreso': esIngreso,
                      });

                      if (context.mounted) Navigator.pop(context);
                      _cargarDatosUsuario();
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
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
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
                onPressed: () async {
                  final userId = supabase.auth.currentUser!.id;
                  await supabase.from('perfiles').update({
                    'ingresos_mes': double.tryParse(ingCtrl.text) ?? 0,
                    'gastos_fijos_mes': double.tryParse(fijosCtrl.text) ?? 0,
                    'ahorro_planeado_mes':
                        double.tryParse(ahorroCtrl.text) ?? 0,
                  }).eq('id', userId);

                  if (context.mounted) Navigator.pop(context);
                  _cargarDatosUsuario();
                },
                child: const Text(
                  'Guardar en mi cuenta',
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
    if (_cargando) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryRed),
        ),
      );
    }

    // Bloqueo si el administrador suspendió esta cuenta
    if (!_cuentaActiva) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.block, size: 64, color: AppColors.primaryRed),
                const SizedBox(height: 16),
                const Text(
                  'Cuenta suspendida',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tu acceso ha sido desactivado por el administrador.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryRed,
                  ),
                  onPressed: () => supabase.auth.signOut(),
                  child: const Text('Cerrar sesión'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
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
                          if (_rol == 'admin')
                            IconButton(
                              tooltip: 'Panel de Administrador',
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AdminPanelScreen(),
                                  ),
                                );
                                _cargarDatosUsuario();
                              },
                              icon: const Icon(
                                Icons.admin_panel_settings_outlined,
                                color: Colors.white,
                              ),
                            ),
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
                            tooltip: 'Cerrar sesión',
                            onPressed: () => supabase.auth.signOut(),
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Hola, $_nombreUsuario',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Disponible hoy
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
                    _ocultarSaldos ? '••••••' : formatearPesos(_disponibleHoy),
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                      color: _disponibleHoy < 0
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

          // Acciones rápidas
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
                      icono: Icons.pie_chart_outline,
                      etiqueta: 'Planeación',
                      onTap: () {
                      Navigator.push(
                      context,
                       MaterialPageRoute(
                       builder: (_) => PlaneacionScreen(movimientos: _movimientos),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _botonAccionCircular(
                      icono: Icons.bar_chart_rounded,
                      etiqueta: 'Resumen',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResumenScreen(
                              movimientos: _movimientos,
                              ingresosMes: _ingresosMes,
                              gastosFijosMes: _gastosFijosMes,
                              ahorroPlaneadoMes: _ahorroPlaneadoMes,
                              ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Movimientos recientes
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 12, 24, 12),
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

          _movimientos.isEmpty
              ? const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'Aún no tienes movimientos guardados en la nube.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final mov = _movimientos[index];
                      final esIngreso = mov['es_ingreso'] == true;
                      final monto = (mov['monto'] as num).toDouble();
                      final categoria = mov['categoria'] ?? 'Otros';
                      final nota = mov['nota'] ?? '';

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 4,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.surfaceGray,
                          child: Icon(
                            iconoPorCategoria(categoria, esIngreso),
                            color: esIngreso
                                ? AppColors.greenOk
                                : AppColors.textPrimary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          categoria,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: nota.isNotEmpty ? Text(nota) : null,
                        trailing: Text(
                          _ocultarSaldos
                              ? '••••'
                              : '${esIngreso ? '+' : '-'} ${formatearPesos(monto)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: esIngreso
                                ? AppColors.greenOk
                                : AppColors.textPrimary,
                          ),
                        ),
                      );
                    },
                    childCount: _movimientos.length,
                  ),
                ),
        ],
      ),
    );
  }
}

// ==========================================
// PANEL DE ADMINISTRADOR
// ==========================================
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  List<Map<String, dynamic>> _usuarios = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarUsuarios();
  }

  Future<void> _cargarUsuarios() async {
    setState(() => _cargando = true);
    final res = await supabase
        .from('perfiles')
        .select()
        .order('creado_en', ascending: false);
    setState(() {
      _usuarios = List<Map<String, dynamic>>.from(res);
      _cargando = false;
    });
  }

  Future<void> _cambiarEstado(String id, bool activoActual) async {
    await supabase
        .from('perfiles')
        .update({'activo': !activoActual})
        .eq('id', id);
    _cargarUsuarios();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administrador'),
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRed),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _usuarios.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final u = _usuarios[index];
                final activo = u['activo'] == true;
                final esAdmin = u['rol'] == 'admin';

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: activo
                        ? AppColors.surfaceGray
                        : AppColors.primaryRed.withValues(alpha: 0.15),
                    child: Icon(
                      esAdmin ? Icons.shield_outlined : Icons.person_outline,
                      color:
                          activo ? AppColors.textPrimary : AppColors.primaryRed,
                    ),
                  ),
                  title: Text(
                    '${u['nombre']} ${esAdmin ? '(Admin)' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${u['correo']} • ${activo ? 'Activo' : 'Suspendido'}',
                  ),
                  trailing: esAdmin
                      ? null
                      : Switch(
                          value: activo,
                          activeTrackColor: AppColors.primaryRed,
                          onChanged: (_) => _cambiarEstado(u['id'], activo),
                        ),
                );
              },
            ),
    );
  }
}