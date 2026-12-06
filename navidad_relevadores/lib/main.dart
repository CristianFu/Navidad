import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const NavidadRelevadoresApp());
}

class NavidadRelevadoresApp extends StatelessWidget {
  const NavidadRelevadoresApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luces Navideñas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07150E),
        useMaterial3: true,
      ),
      home: const ControlNavidadScreen(),
    );
  }
}

class ControlNavidadScreen extends StatefulWidget {
  const ControlNavidadScreen({super.key});

  @override
  State<ControlNavidadScreen> createState() => _ControlNavidadScreenState();
}

class _ControlNavidadScreenState extends State<ControlNavidadScreen> {
  static const String _authToken = 'HNrXSbE24AnFpy02cX3nEduHeNY2MhHY';
  static const String _baseUrl = 'https://blynk.cloud/external/api';

  bool arbolEncendido = false;
  bool seriesEncendidas = false;
  bool cargando = false;
  String estadoTexto = 'Listo para conectar con Blynk';

  @override
  void initState() {
    super.initState();
    _sincronizarEstados();
  }

  Future<void> _sincronizarEstados() async {
    setState(() => cargando = true);
    try {
      final resV0 = await http.get(Uri.parse('$_baseUrl/get?token=$_authToken&V0'));
      final resV1 = await http.get(Uri.parse('$_baseUrl/get?token=$_authToken&V1'));

      if (resV0.statusCode == 200 && resV1.statusCode == 200 && mounted) {
        setState(() {
          arbolEncendido = resV0.body.trim() == '1';
          seriesEncendidas = resV1.body.trim() == '1';
          estadoTexto = 'Sincronizado con Blynk Cloud';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => estadoTexto = 'Sin conexión al consultar estado');
      }
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  Future<void> _setRele(String pinVirtual, bool encender) async {
    final valor = encender ? 1 : 0;
    final url = Uri.parse('$_baseUrl/update?token=$_authToken&$pinVirtual=$valor');

    setState(() => cargando = true);
    try {
      final resp = await http.get(url);
      if (resp.statusCode == 200 && mounted) {
        setState(() {
          if (pinVirtual == 'V0') arbolEncendido = encender;
          if (pinVirtual == 'V1') seriesEncendidas = encender;
          estadoTexto = 'Actualizado en la nube';
        });
      } else if (mounted) {
        setState(() => estadoTexto = 'Error al enviar comando (${resp.statusCode})');
      }
    } catch (_) {
      if (mounted) {
        setState(() => estadoTexto = 'Revisa tu conexión a internet');
      }
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  Future<void> _setAmbos(bool encender) async {
    final valor = encender ? 1 : 0;
    final url = Uri.parse('$_baseUrl/update?token=$_authToken&V0=$valor&V1=$valor');

    setState(() => cargando = true);
    try {
      final resp = await http.get(url);
      if (resp.statusCode == 200 && mounted) {
        setState(() {
          arbolEncendido = encender;
          seriesEncendidas = encender;
          estadoTexto = encender ? 'Todas las luces encendidas' : 'Todas las luces apagadas';
        });
      }
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hayAlgoEncendido = arbolEncendido || seriesEncendidas;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1A0B0C),
                  Color(0xFF0A1F15),
                  Color(0xFF06120C),
                ],
              ),
            ),
          ),
          const _DecoracionCopos(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _encabezadoNavidad(hayAlgoEncendido),
                      const SizedBox(height: 20),
                      _tarjetaLuz(
                        titulo: 'Árbol de Navidad',
                        canal: 'Relevador 1 • Pin V0',
                        encendido: arbolEncendido,
                        icono: Icons.park_rounded,
                        colorLuz: const Color(0xFF2EC4B6),
                        onChanged: cargando ? null : (v) => _setRele('V0', v),
                      ),
                      const SizedBox(height: 16),
                      _tarjetaLuz(
                        titulo: 'Series Navideñas',
                        canal: 'Relevador 2 • Pin V1',
                        encendido: seriesEncendidas,
                        icono: Icons.auto_awesome_rounded,
                        colorLuz: const Color(0xFFFF595E),
                        onChanged: cargando ? null : (v) => _setRele('V1', v),
                      ),
                      const SizedBox(height: 20),
                      _accionesRapidas(),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            cargando ? Icons.sync : Icons.cloud_done_rounded,
                            size: 15,
                            color: const Color(0xFFFFD166).withOpacity(0.8),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            estadoTexto,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.65),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _encabezadoNavidad(bool hayAlgoEncendido) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF7A1C1C), Color(0xFF3E1216)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFFFFD166).withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: hayAlgoEncendido
                ? const Color(0xFFFFD166).withOpacity(0.16)
                : Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD166).withOpacity(0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.ac_unit_rounded,
              color: Color(0xFFFFD166),
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Luces de Navidad',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hayAlgoEncendido ? 'Iluminación activa' : 'Todo en reposo',
                  style: TextStyle(
                    fontSize: 13,
                    color: hayAlgoEncendido
                        ? const Color(0xFFFFD166)
                        : Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: cargando ? null : _sincronizarEstados,
            tooltip: 'Sincronizar estado',
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFFD166)),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaLuz({
    required String titulo,
    required String canal,
    required bool encendido,
    required IconData icono,
    required Color colorLuz,
    required ValueChanged<bool>? onChanged,
  }) {
    const dorado = Color(0xFFFFD166);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: encendido
              ? [colorLuz.withOpacity(0.24), const Color(0xFF152B20)]
              : [const Color(0xFF102119), const Color(0xFF0C1812)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: encendido ? dorado.withOpacity(0.85) : Colors.white.withOpacity(0.1),
          width: encendido ? 1.5 : 1,
        ),
        boxShadow: encendido
            ? [
                BoxShadow(
                  color: colorLuz.withOpacity(0.22),
                  blurRadius: 22,
                  spreadRadius: 1,
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: encendido ? dorado.withOpacity(0.18) : Colors.white.withOpacity(0.05),
              border: Border.all(
                color: encendido ? dorado.withOpacity(0.6) : Colors.white12,
              ),
            ),
            child: Icon(
              icono,
              size: 28,
              color: encendido ? dorado : Colors.white54,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  canal,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.55),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: encendido
                        ? dorado.withOpacity(0.18)
                        : Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    encendido ? 'ENCENDIDO' : 'APAGADO',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: encendido ? dorado : Colors.white54,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 1.1,
            child: Switch(
              value: encendido,
              activeColor: const Color(0xFF1A0B0C),
              activeTrackColor: dorado,
              inactiveThumbColor: Colors.white70,
              inactiveTrackColor: Colors.white12,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _accionesRapidas() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: cargando ? null : () => _setAmbos(true),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFFFD166),
              side: BorderSide(color: const Color(0xFFFFD166).withOpacity(0.45)),
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.wb_incandescent_rounded, size: 18),
            label: const Text('Encender todo'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: cargando ? null : () => _setAmbos(false),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: const BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.power_settings_new_rounded, size: 18),
            label: const Text('Apagar todo'),
          ),
        ),
      ],
    );
  }
}

class _DecoracionCopos extends StatelessWidget {
  const _DecoracionCopos();

  @override
  Widget build(BuildContext context) {
    final random = Random(2026);
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: List.generate(18, (index) {
              final left = random.nextDouble() * constraints.maxWidth;
              final top = random.nextDouble() * constraints.maxHeight;
              final size = 8.0 + random.nextDouble() * 10.0;
              final opacity = 0.05 + random.nextDouble() * 0.08;
              return Positioned(
                left: left,
                top: top,
                child: Icon(
                  Icons.ac_unit,
                  size: size,
                  color: Colors.white.withOpacity(opacity),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}