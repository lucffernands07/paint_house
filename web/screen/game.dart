import 'package:flutter/material.dart';
import '../capitulos/fase11a20.dart';
import '../capitulos/fase1a10.dart';
import '../widget/cenario.dart';
import '../widget/menu_fase.dart';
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
  int _maiorFaseLiberada = 1;
  late List<List<int>> grade;
  late List<List<bool>> pintado;
  late int pincelLinha;
  late int pincelColuna;
  bool _fezPrimeiroDeslize = false;
  Offset? _inicioToque;
  bool _moveuNoToque = false;

  int _moedas = 50;
  int _qtdAr = 1;
  int _qtdJanela2x = 1;
  bool _horizontal = true;
  int _indiceSeta = 0;
  FerramentaBonus _ferramenta = FerramentaBonus.nenhuma;

  bool _mostrandoConclusao = false;
  bool _mostrandoSeletorFases = false;
  int _moedasGanhasUltimaFase = 15;
  final Map<int, int> _estrelasPorFase = {};

  @override
  void initState() {
    super.initState();
    _carregarFase(1);
  }

  void _carregarFase(int numeroFase) {
    final faseValida = ((numeroFase - 1) % 28) + 1;
    final geradorNum = ((faseValida - 1) % 10) + 1;
    final mapa = (widget.blocoFases == 2 || faseValida > 10)
        ? GeradorFase11a20.obterFase(geradorNum, linhas: linhas, colunas: colunas)
        : GeradorFase1a10.obterFase(geradorNum, linhas: linhas, colunas: colunas);

    final novaGrade = List.generate(
      linhas,
      (r) => List.generate(colunas, (c) => r < mapa.length && c < mapa[r].length ? mapa[r][c] : 0),
    );

    int inicioR = 0;
    int inicioC = 0;
    for (int r = 0; r < linhas; r++) {
      final c = novaGrade[r].indexOf(0);
      if (c != -1) {
        inicioR = r;
        inicioC = c;
        break;
      }
    }

    setState(() {
      faseAtual = faseValida;
      if (faseValida > _maiorFaseLiberada) {
        _maiorFaseLiberada = faseValida;
      }
      grade = novaGrade;
      pintado = List.generate(linhas, (_) => List.filled(colunas, false));
      pincelLinha = inicioR;
      pincelColuna = inicioC;
      _fezPrimeiroDeslize = false;
      _ferramenta = FerramentaBonus.nenhuma;
      _mostrandoConclusao = false;
      _mostrandoSeletorFases = false;
    });
  }

  bool _bloqueado(int r, int c) =>
      r < 0 || r >= linhas || c < 0 || c >= colunas || grade[r][c] != 0;

  (int sDr, int sDc, int fimR, int fimC)? _arComSetaAoRedor(int r, int c) {
    const vizinhos = [(0, 1), (0, -1), (1, 0), (-1, 0)];
    for (final (vDr, vDc) in vizinhos) {
      final arR = r + vDr;
      final arC = c + vDc;
      if (arR < 0 || arR >= linhas || arC < 0 || arC >= colunas) continue;
      final cod = grade[arR][arC];
      if (cod < 50 || cod > 53) continue;

      final seta = direcoesSeta.firstWhere((d) => d.codigo == cod);
      int endR = arR;
      int endC = arC;
      while (endR + seta.dr >= 0 &&
          endR + seta.dr < linhas &&
          endC + seta.dc >= 0 &&
          endC + seta.dc < colunas &&
          grade[endR + seta.dr][endC + seta.dc] == cod) {
        endR += seta.dr;
        endC += seta.dc;
      }
      return (seta.dr, seta.dc, endR, endC);
    }
    return null;
  }

  void _deslizar(int dr, int dc) {
    if (_mostrandoConclusao || _mostrandoSeletorFases) return;

    int r = pincelLinha;
    int c = pincelColuna;
    int dirDr = dr;
    int dirDc = dc;
    bool andou = false;
    int saltos = 0;

    if (!_fezPrimeiroDeslize && !_bloqueado(r, c)) {
      pintado[r][c] = true;
      _fezPrimeiroDeslize = true;
    }

    while (saltos < 8) {
      bool moveu = false;
      while (!_bloqueado(r + dirDr, c + dirDc)) {
        r += dirDr;
        c += dirDc;
        pintado[r][c] = true;
        andou = true;
        moveu = true;
      }

      final ar = _arComSetaAoRedor(r, c);
      if (ar != null) {
        final (sDr, sDc, fimR, fimC) = ar;
        final saidaR = fimR + sDr;
        final saidaC = fimC + sDc;
        if (!_bloqueado(saidaR, saidaC) && (saidaR != r || saidaC != c)) {
          r = saidaR;
          c = saidaC;
          pintado[r][c] = true;
          andou = true;
          dirDr = sDr;
          dirDc = sDc;
          saltos++;
          continue;
        }
      }

      if (!moveu && saltos == 0) break;
      break;
    }

    if (!andou) return;
    setState(() {
      pincelLinha = r;
      pincelColuna = c;
    });

    final (pintadas, pintaveis) = _contagemPintura();
    if (pintadas >= pintaveis) {
      const recompensa = 15;
      _moedas += recompensa;
      _moedasGanhasUltimaFase = recompensa;
      _estrelasPorFase[faseAtual] = 3;
      if (faseAtual < 28 && faseAtual + 1 > _maiorFaseLiberada) {
        _maiorFaseLiberada = faseAtual + 1;
      }
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) setState(() => _mostrandoConclusao = true);
      });
    }
  }

  (int pintadas, int pintaveis) _contagemPintura() {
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
    return (pintadas, pintaveis == 0 ? 1 : pintaveis);
  }

  int _percentualPintado() {
    if (!_fezPrimeiroDeslize) return 0;
    final (pintadas, pintaveis) = _contagemPintura();
    return ((pintadas * 100) / pintaveis).round();
  }

  void _colocarBonus(int r1, int c1) {
    final r2 = _horizontal ? r1 : r1 + 1;
    final c2 = _horizontal ? c1 + 1 : c1;
    final isAr = _ferramenta == FerramentaBonus.ar;
    final qtdAtual = isAr ? _qtdAr : _qtdJanela2x;

    if (qtdAtual <= 0 || r1 < 0 || c1 < 0 || r2 >= linhas || c2 >= colunas) {
      _aviso('Sem espaço para os 2 blocos nessa posição.');
      return;
    }

    final ocupaPincel = (r1 == pincelLinha && c1 == pincelColuna) ||
        (r2 == pincelLinha && c2 == pincelColuna);
    if (grade[r1][c1] != 0 || grade[r2][c2] != 0 || ocupaPincel) {
      _aviso('Escolha 2 células livres sem o pincel.');
      return;
    }

    setState(() {
      grade[r1][c1] = grade[r2][c2] = isAr ? direcoesSeta[_indiceSeta].codigo : 7;
      if (isAr) {
        _qtdAr--;
      } else {
        _qtdJanela2x--;
      }
      _ferramenta = FerramentaBonus.nenhuma;
    });
  }

  void _aviso(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _verVideo(bool isAr) async {
    _aviso('Exibindo vídeo recompensado...');
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => isAr ? _qtdAr++ : _qtdJanela2x++);
    _aviso(isAr ? '+1 Ar-Condicionado liberado!' : '+1 Janela Dupla liberada!');
  }

  void _alternarFerramenta(FerramentaBonus alvo, int qtd, bool isAr) {
    if (_ferramenta == alvo) {
      setState(() => _ferramenta = FerramentaBonus.nenhuma);
    } else if (qtd > 0) {
      setState(() => _ferramenta = alvo);
    } else {
      _verVideo(isAr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pct = _percentualPintado();
    final corTinta = CenarioTema.porCapitulo(widget.capitulo).corTintaPadrao;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF38BDF8), Color(0xFF0284C7), Color(0xFF0369A1)],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                            ),
                            Text(
                              'Cap. ${widget.capitulo} • Fase $faseAtual',
                              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            IconButton(
                              onPressed: () => _carregarFase(faseAtual),
                              icon: const Icon(Icons.refresh, color: Colors.white, size: 28),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 240,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: pct / 100,
                              minHeight: 8,
                              backgroundColor: Colors.white.withValues(alpha: 0.35),
                              valueColor: AlwaysStoppedAnimation<Color>(corTinta),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pintado: $pct%',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final maxW = (constraints.maxWidth - 85) / colunas;
                              final maxH = (constraints.maxHeight - 165) / linhas;
                              final celula = (maxW < maxH ? maxW : maxH).clamp(32.0, 42.0);
                              final larguraGrade = colunas * celula;
                              final alturaGrade = linhas * celula;
                              final topoGradeY = (constraints.maxHeight - (alturaGrade + celula * 0.72 + 26)) / 2 +
                                  (celula * 0.72 + 16);

                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapUp: (d) {
                                  if (_ferramenta == FerramentaBonus.nenhuma) return;
                                  final esqX = (constraints.maxWidth - larguraGrade) / 2;
                                  _colocarBonus(
                                    ((d.localPosition.dy - topoGradeY) / celula).floor(),
                                    ((d.localPosition.dx - esqX) / celula).floor(),
                                  );
                                },
                                onPanStart: (d) {
                                  if (_ferramenta != FerramentaBonus.nenhuma) return;
                                  _inicioToque = d.localPosition;
                                  _moveuNoToque = false;
                                },
                                onPanUpdate: (d) {
                                  if (_ferramenta != FerramentaBonus.nenhuma ||
                                      _moveuNoToque ||
                                      _inicioToque == null) {
                                    return;
                                  }
                                  final delta = d.localPosition - _inicioToque!;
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
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Parede(
                                        linhas: linhas,
                                        colunas: colunas,
                                        grade: grade,
                                        pintado: pintado,
                                        pincelLinha: pincelLinha,
                                        pincelColuna: pincelColuna,
                                        corTinta: corTinta,
                                        capitulo: widget.capitulo,
                                        tamanhoCelula: celula,
                                      ),
                                    ),
                                    if (_ferramenta != FerramentaBonus.nenhuma)
                                      Positioned(
                                        left: (constraints.maxWidth - larguraGrade) / 2,
                                        top: topoGradeY,
                                        width: larguraGrade,
                                        height: alturaGrade,
                                        child: IgnorePointer(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(color: const Color(0xFF16A34A), width: 2),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                height: 22,
                color: const Color(0xFF9CA3AF),
              ),
              Container(
                width: double.infinity,
                height: 46,
                color: const Color(0xFF374151),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    6,
                    (_) => Container(
                      width: 34,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBBF24),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
              MenuFase(
                moedas: _moedas,
                qtdAr: _qtdAr,
                qtdJanela2x: _qtdJanela2x,
                horizontal: _horizontal,
                indiceSeta: _indiceSeta,
                ferramenta: _ferramenta,
                onAlternarOrientacao: () => setState(() => _horizontal = !_horizontal),
                onAlternarSeta: () =>
                    setState(() => _indiceSeta = (_indiceSeta + 1) % direcoesSeta.length),
                onSelecionarAr: () => _alternarFerramenta(FerramentaBonus.ar, _qtdAr, true),
                onSelecionarJanela2x: () =>
                    _alternarFerramenta(FerramentaBonus.janela2x, _qtdJanela2x, false),
                onAbrirFases: () => setState(() => _mostrandoSeletorFases = true),
                onAbrirLoja: () => abrirLojaMenuFase(
                  context: context,
                  moedas: _moedas,
                  qtdAr: _qtdAr,
                  qtdJanela2x: _qtdJanela2x,
                  onAtualizarEstado: (novoSaldo, novoAr, novaJanela) => setState(() {
                    _moedas = novoSaldo;
                    _qtdAr = novoAr;
                    _qtdJanela2x = novaJanela;
                  }),
                  onVerVideo: _verVideo,
                ),
              ),
            ],
          ),
          if (_mostrandoConclusao)
            Positioned.fill(
              child: TelaConclusaoFase(
                faseConcluida: faseAtual,
                estrelas: _estrelasPorFase[faseAtual] ?? 3,
                moedasGanhas: _moedasGanhasUltimaFase,
                moedasTotais: _moedas,
                onProximaFase: () => _carregarFase(faseAtual + 1),
                onRepetir: () => _carregarFase(faseAtual),
                onVoltarInicio: () => Navigator.pop(context),
              ),
            ),
          if (_mostrandoSeletorFases)
            Positioned.fill(
              child: TelaSelecaoFases(
                faseAtual: faseAtual,
                maiorFaseLiberada: _maiorFaseLiberada,
                estrelasPorFase: _estrelasPorFase,
                onSelecionarFase: _carregarFase,
                onFechar: () => setState(() => _mostrandoSeletorFases = false),
              ),
            ),
        ],
      ),
    );
  }
}
