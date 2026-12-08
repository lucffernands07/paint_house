import 'package:flutter/material.dart';
import 'config.dart';
import 'game.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int capituloSelecionado = 1;
  int blocoSelecionado = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141824),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF23293B),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFF5B800)),
                    ),
                    child: Text(
                      'CAP 0$capituloSelecionado',
                      style: const TextStyle(
                        color: Color(0xFFF5B800),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ConfigScreen()),
                      );
                    },
                    icon: const Icon(Icons.settings, color: Colors.white),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5B800),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66F5B800),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.format_paint,
                    size: 46,
                    color: Color(0xFF141824),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'PAINT HOUSE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Deslize e cubra toda a parede',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFA0A8C0),
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              const Text(
                'CENÁRIO',
                style: TextStyle(
                  color: Color(0xFFA0A8C0),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _cardSelecao(
                      titulo: 'CAP 1',
                      subtitulo: 'Manhã',
                      selecionado: capituloSelecionado == 1,
                      onTap: () => setState(() => capituloSelecionado = 1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _cardSelecao(
                      titulo: 'CAP 2',
                      subtitulo: 'Manhã',
                      selecionado: capituloSelecionado == 2,
                      onTap: () => setState(() => capituloSelecionado = 2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _cardSelecao(
                      titulo: 'CAP 3',
                      subtitulo: 'Noite',
                      selecionado: capituloSelecionado == 3,
                      onTap: () => setState(() => capituloSelecionado = 3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'BLOCO DE FASES',
                style: TextStyle(
                  color: Color(0xFFA0A8C0),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _cardBloco(
                      icone: Icons.grid_view_rounded,
                      titulo: 'FASES 1–10',
                      subtitulo: 'Porta + Janela',
                      selecionado: blocoSelecionado == 1,
                      onTap: () => setState(() => blocoSelecionado = 1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _cardBloco(
                      icone: Icons.tag,
                      titulo: 'FASES 11–20',
                      subtitulo: '+ Ralo na base',
                      selecionado: blocoSelecionado == 2,
                      onTap: () => setState(() => blocoSelecionado = 2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5B800),
                    foregroundColor: const Color(0xFF141824),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          capitulo: capituloSelecionado,
                          blocoFases: blocoSelecionado,
                        ),
                      ),
                    );
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow, size: 24),
                      SizedBox(width: 6),
                      Text(
                        'JOGAR',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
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

  Widget _cardSelecao({
    required String titulo,
    required String subtitulo,
    required bool selecionado,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: selecionado ? const Color(0xFFF5B800) : const Color(0xFF1F2536),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selecionado ? const Color(0xFFF5B800) : const Color(0xFF2D354C),
          ),
        ),
        child: Column(
          children: [
            Text(
              titulo,
              style: TextStyle(
                color: selecionado ? const Color(0xFF141824) : Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitulo,
              style: TextStyle(
                color: selecionado ? const Color(0xFF2B2610) : const Color(0xFFA0A8C0),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardBloco({
    required IconData icone,
    required String titulo,
    required String subtitulo,
    required bool selecionado,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2536),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selecionado ? const Color(0xFFF5B800) : const Color(0xFF2D354C),
            width: selecionado ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icone,
              color: selecionado ? const Color(0xFFF5B800) : const Color(0xFFA0A8C0),
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    style: const TextStyle(
                      color: Color(0xFFA0A8C0),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
