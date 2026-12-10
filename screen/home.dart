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
                  Chip(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                    avatar: const Icon(Icons.monetization_on_rounded, color: Color(0xFFF59E0B), size: 18),
                    label: Text('$moedas', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF3F2E26))),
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
              const Center(
                child: CircleAvatar(
                  radius: 38,
                  backgroundColor: Color(0xFFF59E0B),
                  child: Icon(Icons.format_paint_rounded, color: Colors.white, size: 36),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'PAINT HOUSE',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF4A2E2B)),
              ),
              const Text(
                'Deslize e cubra toda a parede',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF78685E)),
              ),
              const Spacer(),
              Row(
                children: _caps.map((c) {
                  final on = c.n == capSel;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: c.n == 1 ? 6 : 0, left: c.n == 2 ? 6 : 0),
                      child: ChoiceChip(
                        showCheckmark: false,
                        selected: on,
                        selectedColor: const Color(0xFFF59E0B),
                        backgroundColor: Colors.white,
                        side: BorderSide(color: on ? const Color(0xFFB45309) : const Color(0xFFE5E7EB)),
                        onSelected: (_) => setState(() => capSel = c.n),
                        label: SizedBox(
                          width: double.infinity,
                          child: Column(
                            children: [
                              Text(
                                c.nome,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: on ? Colors.white : const Color(0xFF3F2E26),
                                ),
                              ),
                              Text(
                                'Fases ${c.ini}–${c.fim}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: on ? Colors.white : const Color(0xFF78685E),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _jogar,
                  child: const Text('JOGAR', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
