import 'package:flutter/material.dart';
import 'config.dart';
import 'game.dart';

class _CapituloItem {
  final int num;
  final String titulo;
  final Color cor;
  final String badge;

  const _CapituloItem({
    required this.num,
    required this.titulo,
    required this.cor,
    required this.badge,
  });
}

class _BlocoItem {
  final int idx;
  final String titulo;
  final String sub;
  final IconData icone;

  const _BlocoItem({
    required this.idx,
    required this.titulo,
    required this.sub,
    required this.icone,
  });
}

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int capituloSelecionado = 1;
  int blocoSelecionado = 0;

  final List<_CapituloItem> capitulos = const [
    _CapituloItem(
      num: 1,
      titulo: 'Bairro • Manhã',
      cor: Color(0xFFFFB300),
      badge: 'CAP 01',
    ),
    _CapituloItem(
      num: 2,
      titulo: 'Cidade • Manhã',
      cor: Color(0xFF29B6F6),
      badge: 'CAP 02',
    ),
    _CapituloItem(
      num: 3,
      titulo: 'Cidade • Noite',
      cor: Color(0xFF3949AB),
      badge: 'CAP 03',
    ),
  ];

  final List<_BlocoItem> blocos = const [
    _BlocoItem(
      idx: 0,
      titulo: 'FASES 1–10',
      sub: 'Porta + Janela',
      icone: Icons.window,
    ),
    _BlocoItem(
      idx: 1,
      titulo: 'FASES 11–20',
      sub: '+ Ralo na base',
      icone: Icons.grid_4x4,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final capAtual = capitulos[capituloSelecionado - 1];
    final corTema = capAtual.cor;

    return Scaffold(
      backgroundColor: const Color(0xFF1B1F2A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: corTema.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: corTema.withOpacity(0.6)),
                    ),
                    child: Text(
                      capAtual.badge,
                      style: TextStyle(
                        color: corTema,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ConfigScreen()),
                      );
                    },
                    icon: const Icon(Icons.settings_rounded),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [corTema, corTema.withOpacity(0.7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: corTema.withOpacity(0.35),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.format_paint_rounded,
                        size: 46,
                        color: Color(0xFF14171F),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'PAINT HOUSE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Deslize e cubra toda a parede',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Text(
                'CENÁRIO',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: capitulos.map((cap) {
                  final selecionado = cap.num == capituloSelecionado;
                  final c = cap.cor;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: cap.num == 3 ? 0 : 8),
                      child: GestureDetector(
                        onTap: () => setState(() => capituloSelecionado = cap.num),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          decoration: BoxDecoration(
                            color: selecionado ? c : const Color(0xFF262C3D),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selecionado ? Colors.white : Colors.white12,
                              width: selecionado ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'CAP ${cap.num}',
                                style: TextStyle(
                                  color: selecionado ? const Color(0xFF14171F) : Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                cap.titulo.split(' • ').last,
                                style: TextStyle(
                                  color: selecionado
                                      ? const Color(0xFF14171F).withOpacity(0.85)
                                      : Colors.white60,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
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
              const SizedBox(height: 16),
              const Text(
                'BLOCO DE FASES',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: blocos.map((b) {
                  final selecionado = b.idx == blocoSelecionado;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: b.idx == 0 ? 10 : 0),
                      child: GestureDetector(
                        onTap: () => setState(() => blocoSelecionado = b.idx),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: selecionado ? const Color(0xFF2F374D) : const Color(0xFF262C3D),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selecionado ? corTema : Colors.white12,
                              width: selecionado ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                b.icone,
                                color: selecionado ? corTema : Colors.white70,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      b.titulo,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      b.sub,
                                      style: const TextStyle(
                                        color: Colors.white60,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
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
              const SizedBox(height: 24),
              SizedBox(
                height: 58,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: corTema,
                    foregroundColor: const Color(0xFF14171F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 6,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          capitulo: capituloSelecionado,
                          blocoInicial: blocoSelecionado,
                        ),
                      ),
                    );
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded, size: 28),
                      SizedBox(width: 6),
                      Text(
                        'JOGAR',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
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