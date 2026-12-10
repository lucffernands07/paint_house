import 'package:flutter/material.dart';
import '../services/save_local.dart';
import 'config.dart';
import 'game.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _caps = [
    (n: 1, nome: 'Capítulo 1', ini: 1, fim: 10, bloco: 1),
    (n: 2, nome: 'Capítulo 2', ini: 11, fim: 20, bloco: 2),
  ];

  int capSel = 1;
  int moedas = 50;

  @override
  void initState() {
    super.initState();
    _syncMoedas();
  }

  void _syncMoedas() {
    final m = SaveLocal.carregar()['moedas'] as int?;
    if (mounted && m != null) setState(() => moedas = m);
  }

  void _jogar() {
    final c = _caps.firstWhere((e) => e.n == capSel);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(capitulo: c.n, blocoFases: c.bloco)),
    ).then((_) => _syncMoedas());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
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
                      boxShadow: const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 2))],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.monetization_on_rounded, color: Color(0xFFF59E0B), size: 20),
                          const SizedBox(width: 6),
                          Text(
                            '$moedas',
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
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ConfigScreen()),
                    ).then((_) => _syncMoedas()),
                    icon: const Icon(Icons.settings, color: Color(0xFF4A2E2B)),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(20),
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
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF4A2E2B)),
              ),
              const SizedBox(height: 6),
              const Text(
                'Deslize e cubra toda a parede',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF78685E)),
              ),
              const Spacer(),
              Row(
                children: _caps.map((c) {
                  final on = c.n == capSel;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: c.n == 1 ? 6 : 0, left: c.n == 2 ? 6 : 0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => capSel = c.n),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: on ? const Color(0xFFF59E0B) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: on ? const Color(0xFFB45309) : const Color(0xFFE5E7EB),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: on ? const Color(0xFFB45309) : const Color(0xFFD1D5DB),
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                            child: Column(
                              children: [
                                Text(
                                  c.nome,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: on ? Colors.white : const Color(0xFF3F2E26),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Fases ${c.ini}–${c.fim}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: on ? Colors.white : const Color(0xFF78685E),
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
              const SizedBox(height: 22),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [BoxShadow(color: Color(0xFFB91C1C), offset: Offset(0, 4))],
                ),
                child: SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _jogar,
                    child: const Text(
                      'JOGAR',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.6),
                    ),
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
