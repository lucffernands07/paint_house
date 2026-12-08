import 'package:flutter/material.dart';
import '../capitulos/fase11a20.dart';
import '../capitulos/fase1a10.dart';
import '../widget/cenario.dart';
import '../widget/parede.dart';

class GameScreen extends StatefulWidget {
  final int capitulo;
  final int blocoFases;

  const GameScreen({
    super.key,
    required this.capitulo,
    required this.blocoFases,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int linhas = 7;
  static const int colunas = 6;

  int faseAtual = 1;
  late List<List<int>> grade;
  late List<List<bool>> pintado;
  late int pincelLinha;
  late int pincelColuna;
  bool _fezPrimeiroDeslize = false;
  Offset? _inicioToque;
  bool _moveuNoToque = false;

  @override
  void initState() {
    super.initState();
    _carregarFase(1);
  }

  List<List<int>> _obterMatrizFase(int numeroFase) {
    final mapa = widget.blocoFases == 2
        ? GeradorFase11a20.obterFase(numeroFase, linhas: linhas, colunas: colunas)
        : GeradorFase1a10.obterFase(numeroFase, linhas: linhas, colunas: colunas);

    return List.generate(
      linhas,
      (r) => List.generate(
        colunas,
        (c) => (r < mapa.length && c < mapa[r].length) ? mapa[r][c] : 0,
      ),
    );
  }

  void _carregarFase(int numeroFase) {
    const totalFases = 10;
    final faseValida = ((numeroFase - 1) % totalFases) + 1;
    final novaGrade = _obterMatrizFase(faseValida);

    int inicioR = 0;
    int inicioC = 0;
    bool encontrou = false;

    for (int r = 0; r < linhas && !encontrou; r++) {
      for (int c = 0; c < colunas; c++) {
        if (novaGrade[r][c] == 0) {
          inicioR = r;
          inicioC = c;
          encontrou = true;
          break;
        }
      }
    }

    final novaPintura = List.generate(
      linhas,
      (_) => List.generate(colunas, (_) => false),
    );

    setState(() {
      faseAtual = faseValida;
      grade = novaGrade;
      pintado = novaPintura;
      pincelLinha = inicioR;
      pincelColuna = inicioC;
      _fezPrimeiroDeslize = false;
    });
  }

  bool _ehBloqueado(int r, int c) {
    if (r < 0 || r >= linhas || c < 0 || c >= colunas) return true;
    return grade[r][c] != 0;
  }

  void _deslizar(int dr, int dc) {
    int r = pincelLinha;
    int c = pincelColuna;
    bool andou = false;

    if (!_fezPrimeiroDeslize && !_ehBloqueado(r, c)) {
      pintado[r][c] = true;
      _fezPrimeiroDeslize = true;
    }

    while (!_ehBloqueado(r + dr, c + dc)) {
      r += dr;
      c += dc;
      pintado[r][c] = true;
      andou = true;
    }

    if (!andou) return;

    setState(() {
      pincelLinha = r;
      pincelColuna = c;
    });

    if (_todasPintadas()) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        _carregarFase(faseAtual + 1);
      });
    }
  }

  bool _todasPintadas() {
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (grade[r][c] == 0 && !pintado[r][c]) {
          return false;
        }
      }
    }
    return true;
  }

  int _percentualPintado() {
    if (!_fezPrimeiroDeslize) return 0;
    int pintaveis = 0;
    int pintadas = 0;
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (grade[r][c] == 0) {
          pintaveis++;
          if (pintado[r][c]) pintadas++;
        }
      }
    }
    if (pintaveis == 0) return 100;
    return ((pintadas * 100) / pintaveis).round();
  }

  Color _corDoCapitulo() {
    return CenarioTema.porCapitulo(widget.capitulo).corTintaPadrao;
  }

  @override
  Widget build(BuildContext context) {
    final pct = _percentualPintado();

    return Scaffold(
      body: CenarioWidget(
        capitulo: widget.capitulo,
        child: SafeArea(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Color(0xFF222831)),
                  ),
                  Text(
                    'Cap. ${widget.capitulo} • Fase $faseAtual',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222831),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _carregarFase(faseAtual),
                    icon: const Icon(Icons.refresh, color: Color(0xFF222831)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 240,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: pct / 100,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.55),
                    valueColor: AlwaysStoppedAnimation<Color>(_corDoCapitulo()),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pintado: $pct%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF222831),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = (constraints.maxWidth - 85) / colunas;
                    final maxH = (constraints.maxHeight - 165) / linhas;
                    final celula = (maxW < maxH ? maxW : maxH).clamp(32.0, 42.0);

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (details) {
                        _inicioToque = details.localPosition;
                        _moveuNoToque = false;
                      },
                      onPanUpdate: (details) {
                        if (_moveuNoToque || _inicioToque == null) return;
                        final delta = details.localPosition - _inicioToque!;
                        if (delta.distance < 18) return;
                        _moveuNoToque = true;
                        if (delta.dx.abs() > delta.dy.abs()) {
                          _deslizar(0, delta.dx > 0 ? 1 : -1);
                        } else {
                          _deslizar(delta.dy > 0 ? 1 : -1, 0);
                        }
                      },
                      onPanEnd: (_) {
                        _inicioToque = null;
                        _moveuNoToque = false;
                      },
                      child: Center(
                        child: Parede(
                          linhas: linhas,
                          colunas: colunas,
                          grade: grade,
                          pintado: pintado,
                          pincelLinha: pincelLinha,
                          pincelColuna: pincelColuna,
                          corTinta: _corDoCapitulo(),
                          capitulo: widget.capitulo,
                          tamanhoCelula: celula,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
