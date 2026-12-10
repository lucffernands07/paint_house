import 'package:flutter/material.dart';
import '../services/capitulos_regras.dart';
import '../services/save_local.dart';
import 'config.dart';
import 'game.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int capituloSelecionado = 1;
  int _moedas = 50;

  @override
  void initState() {
    super.initState();
    final dados = SaveLocal.carregar();
    _moedas = dados['moedas'] as int? ?? 50;
  }

  void _atualizarMoedas() {
    final dados = SaveLocal.carregar();
    if (!mounted) return;
    setState(() {
      _moedas = dados['moedas'] as int? ?? _moedas;
    });
  }

  void _abrirJogo() {
    final cap = CapitulosRegras.porNumero(capituloSelecionado);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          capitulo: cap.numero,
          blocoFases: CapitulosRegras.blocoPorCapitulo(cap.numero),
        ),
      ),
    ).then((_) => _atualizarMoedas());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.monetization_on_rounded, color: Color(0xFFF59E0B), size: 20),
                          const SizedBox(width: 6),
                          Text(
                            '$_moedas',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                              color: Color(0xFF3F2E26),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ConfigScreen()),
                      ).then((_) => _atualizarMoedas());
                    },
                    icon: const Icon(Icons.settings, color: Color(0xFF4A2E2B)),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [BoxShadow(color: Color(0xFFB45309), offset: Offset(0, 5))],
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Icon(Icons.format_paint_rounded, color: Colors.white, size: 42),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'PAINT HOUSE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: Color(0xFF4A2E2B),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Deslize e cubra toda a parede',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF78685E),
                ),
              ),
              const Spacer(),
              Row(
                children: CapitulosRegras.capitulos.map((cap) {
                  final selecionado = cap.numero == capituloSelecionado;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: cap.numero == 1 ? 6 : 0,
                        left: cap.numero == 2 ? 6 : 0,
                      ),
                      child: InkWell(
                        onTap: () => setState(() => capituloSelecionado = cap.numero),
                        borderRadius: BorderRadius.circular(14),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: selecionado ? const Color(0xFFF59E0B) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selecionado ? const Color(0xFFB45309) : const Color(0xFFE5E7EB),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: selecionado ? const Color(0xFFB45309) : const Color(0x14000000),
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                            child: Column(
                              children: [
                                Text(
                                  cap.titulo,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: selecionado ? Colors.white : const Color(0xFF3F2E26),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Fases ${cap.faseInicial}–${cap.faseFinal}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selecionado
                                        ? Colors.white.withValues(alpha: 0.92)
                                        : const Color(0xFF78685E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _abrirJogo,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded, size: 24),
                      SizedBox(width: 6),
                      Text(
                        'JOGAR',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
