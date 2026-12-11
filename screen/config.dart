import 'package:flutter/material.dart';
import '../services/save_local.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  static const _fundo = Color(0xFFFAF6F0);
  static const _borda = Color(0xFFE5E7EB);
  static const _sombra = Color(0xFFD1D5DB);
  static const _texto = Color(0xFF3F2E26);
  static const _subtexto = Color(0xFF78685E);
  static const _destaque = Color(0xFFF59E0B);

  bool somAtivado = true;
  bool vibracaoAtivada = true;
  double velocidadePincel = 1.0;

  @override
  void initState() {
    super.initState();
    final m = SaveLocal.carregar();
    somAtivado = m['somAtivado'] as bool? ?? true;
    vibracaoAtivada = m['vibracaoAtivada'] as bool? ?? true;
    velocidadePincel = ((m['velocidadePincel'] as num?)?.toDouble() ?? 1.0).clamp(0.5, 2.0);
  }

  void _persistir() => SaveLocal.salvar(
        somAtivado: somAtivado,
        vibracaoAtivada: vibracaoAtivada,
        velocidadePincel: velocidadePincel,
      );

  Widget _cartao({required Widget child}) => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borda, width: 1.5),
          boxShadow: const [BoxShadow(color: _sombra, offset: Offset(0, 3))],
        ),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: child),
      );

  Widget _chave(String titulo, bool valor, ValueChanged<bool> onChanged) => _cartao(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                titulo,
                style: const TextStyle(color: _texto, fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
            Switch(
              value: valor,
              activeTrackColor: _destaque,
              onChanged: (v) {
                setState(() => valor == somAtivado ? somAtivado = v : vibracaoAtivada = v);
                _persistir();
              },
            ),
          ],
        ),
      );

  @override
  void dispose() {
    _persistir();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fundo,
      appBar: AppBar(
        backgroundColor: _fundo,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            _persistir();
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_rounded, color: _texto),
        ),
        title: const Text(
          'Configurações',
          style: TextStyle(color: _texto, fontSize: 20, fontWeight: FontWeight.w900),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1.5),
          child: ColoredBox(color: _borda, child: SizedBox(width: double.infinity, height: 1.5)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          _cartao(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Efeitos sonoros',
                    style: TextStyle(color: _texto, fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
                Switch(
                  value: somAtivado,
                  activeTrackColor: _destaque,
                  onChanged: (v) {
                    setState(() => somAtivado = v);
                    _persistir();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _cartao(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Vibração (Android)',
                    style: TextStyle(color: _texto, fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
                Switch(
                  value: vibracaoAtivada,
                  activeTrackColor: _destaque,
                  onChanged: (v) {
                    setState(() => vibracaoAtivada = v);
                    _persistir();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Velocidade do pincel',
                      style: TextStyle(color: _texto, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${velocidadePincel.toStringAsFixed(1)}x',
                      style: const TextStyle(color: _subtexto, fontSize: 14, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                Slider(
                  min: 0.5,
                  max: 2.0,
                  divisions: 6,
                  activeColor: _destaque,
                  inactiveColor: _borda,
                  value: velocidadePincel,
                  onChanged: (v) => setState(() => velocidadePincel = v),
                  onChangeEnd: (v) {
                    setState(() => velocidadePincel = v);
                    _persistir();
                  },
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
