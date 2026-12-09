import 'package:flutter/material.dart';
import '../capitulos/fase11a20.dart';
import '../capitulos/fase1a10.dart';
import '../widget/cenario.dart';
import '../widget/menu_fase.dart';
import '../widget/parede.dart';

class GameScreen extends StatefulWidget {
  final int capitulo, blocoFases;
  const GameScreen({super.key, required this.capitulo, required this.blocoFases});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int linhas = 7, colunas = 6;

  int faseAtual = 1, _maiorFaseLiberada = 1, _moedas = 50, _qtdAr = 1, _qtdJanela2x = 1, _indiceSeta = 0;
  int _moedasGanhasUltimaFase = 15;
  late List<List<int>> grade;
  late List<List<bool>> pintado;
  late int pincelLinha, pincelColuna;
  bool _fezPrimeiroDeslize = false, _horizontal = true, _moveuNoToque = false;
  bool _mostrandoConclusao = false, _mostrandoSeletorFases = false;
  Offset? _inicioToque;
  FerramentaBonus _ferramenta = FerramentaBonus.nenhuma;
  final Map<int, int> _estrelasPorFase = {};

  @override
  void initState() {
    super.initState();
    _carregarFase(1);
  }

  bool _codigoAr(int v) => v == 5 || (v >= 50 && v <= 53);

  List<List<int>> _mapaFase(int fase) {
    final gNum = ((fase - 1) % 10) + 1;
    final base = (widget.blocoFases == 2 || fase > 10)
        ? GeradorFase11a20.obterFase(gNum, linhas: linhas, colunas: colunas)
        : GeradorFase1a10.obterFase(gNum, linhas: linhas, colunas: colunas);

    final g = List.generate(
      linhas,
      (r) => List.generate(colunas, (c) {
        final v = r < base.length && c < base[r].length ? base[r][c] : 0;
        return _codigoAr(v) ? 0 : v;
      }),
    );

    if (fase > 1) {
      if (fase.isEven) {
        for (int r = 0; r < linhas; r++) {
          for (int c = 0; c < colunas ~/ 2; c++) {
            final esp = colunas - 1 - c;
            final tmp = g[r][c];
            g[r][c] = g[r][esp];
            g[r][esp] = tmp;
          }
        }
      }
      final er = (fase * 2) % (linhas - 2) + 1;
      final ec = (fase * 3) % (colunas - 2) + 1;
      if (g[er][ec] == 0) g[er][ec] = 3;
    }

    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (_codigoAr(g[r][c])) g[r][c] = 0;
      }
    }
    return g;
  }

  void _carregarFase(int numero) {
    final f = ((numero - 1) % 28) + 1;
    final g = _mapaFase(f);
    int ir = 0, ic = 0;
    for (int r = 0; r < linhas; r++) {
      final c = g[r].indexOf(0);
      if (c != -1) {
        ir = r;
        ic = c;
        break;
      }
    }
    setState(() {
      faseAtual = f;
      if (f > _maiorFaseLiberada) _maiorFaseLiberada = f;
      grade = g;
      pintado = List.generate(linhas, (_) => List.filled(colunas, false));
      pincelLinha = ir;
      pincelColuna = ic;
      _fezPrimeiroDeslize = false;
      _ferramenta = FerramentaBonus.nenhuma;
      _mostrandoConclusao = false;
      _mostrandoSeletorFases = false;
    });
  }

  bool _bloqueado(int r, int c) => r < 0 || r >= linhas || c < 0 || c >= colunas || grade[r][c] != 0;

  bool _encostaEmObjeto(int r, int c, Set<(int, int)> ocupadas) {
    for (final (dr, dc) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
      final nr = r + dr, nc = c + dc;
      if (ocupadas.contains((nr, nc))) continue;
      if (nr >= 0 && nr < linhas && nc >= 0 && nc < colunas && grade[nr][nc] != 0) {
        return true;
      }
    }
    return false;
  }

  (int, int, int, int)? _arComSeta(int r, int c) {
    for (final (vDr, vDc) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
      final arR = r + vDr, arC = c + vDc;
      if (arR < 0 || arR >= linhas || arC < 0 || arC >= colunas) continue;
      final cod = grade[arR][arC];
      if (cod < 50 || cod > 53) continue;
      final seta = direcoesSeta.firstWhere((d) => d.codigo == cod);
      int endR = arR, endC = arC;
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
    int r = pincelLinha, c = pincelColuna, dDr = dr, dDc = dc, saltos = 0;
    bool andou = false;
    if (!_fezPrimeiroDeslize && !_bloqueado(r, c)) {
      pintado[r][c] = true;
      _fezPrimeiroDeslize = true;
    }
    while (saltos < 8) {
      bool moveu = false;
      while (!_bloqueado(r + dDr, c + dDc)) {
        r += dDr;
        c += dDc;
        pintado[r][c] = true;
        andou = true;
        moveu = true;
      }
      final ar = _arComSeta(r, c);
      if (ar != null) {
        final (sDr, sDc, fimR, fimC) = ar;
        final sr = fimR + sDr, sc = fimC + sDc;
        if (!_bloqueado(sr, sc) && (sr != r || sc != c)) {
          r = sr;
          c = sc;
          pintado[r][c] = true;
          andou = true;
          dDr = sDr;
          dDc = sDc;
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
    final (pintadas, pintaveis) = _contagem();
    if (pintadas >= pintaveis) {
      _moedas += 15;
      _moedasGanhasUltimaFase = 15;
      _estrelasPorFase[faseAtual] = 3;
      if (faseAtual < 28 && faseAtual + 1 > _maiorFaseLiberada) _maiorFaseLiberada = faseAtual + 1;
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) setState(() => _mostrandoConclusao = true);
      });
    }
  }

  (int, int) _contagem() {
    int pintaveis = 0, pintadas = 0;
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

  void _colocarBonus(int r1, int c1) {
    final isAr = _ferramenta == FerramentaBonus.ar;
    if (!isAr) {
      if (_qtdJanela2x <= 0 || r1 < 0 || c1 < 0 || r1 >= linhas || c1 >= colunas) {
        _aviso('Toque dentro da grade da parede para colocar a janela.');
        return;
      }
      if (grade[r1][c1] != 0 || (r1 == pincelLinha && c1 == pincelColuna)) {
        _aviso('Escolha 1 célula livre sem o pincel.');
        return;
      }
      if (_encostaEmObjeto(r1, c1, {(r1, c1)})) {
        _aviso('Não pode colocar objeto encostado em outro para não travar a fase.');
        return;
      }
      setState(() {
        grade = [
          for (int r = 0; r < linhas; r++)
            [
              for (int c = 0; c < colunas; c++)
                (r == r1 && c == c1) ? 2 : grade[r][c],
            ],
        ];
        _qtdJanela2x--;
        _ferramenta = FerramentaBonus.nenhuma;
      });
      return;
    }

    final r2 = _horizontal ? r1 : r1 + 1, c2 = _horizontal ? c1 + 1 : c1;
    if (_qtdAr <= 0 || r1 < 0 || c1 < 0 || r2 >= linhas || c2 >= colunas) {
      _aviso('Sem espaço para os 2 blocos nessa posição.');
      return;
    }
    final noPincel = (r1 == pincelLinha && c1 == pincelColuna) || (r2 == pincelLinha && c2 == pincelColuna);
    if (grade[r1][c1] != 0 || grade[r2][c2] != 0 || noPincel) {
      _aviso('Escolha 2 células livres sem o pincel.');
      return;
    }
    final ocupadas = {(r1, c1), (r2, c2)};
    if (_encostaEmObjeto(r1, c1, ocupadas) || _encostaEmObjeto(r2, c2, ocupadas)) {
      _aviso('Não pode colocar objeto encostado em outro para não travar a fase.');
      return;
    }
    setState(() {
      grade = [
        for (int r = 0; r < linhas; r++)
          [
            for (int c = 0; c < colunas; c++)
              ((r == r1 && c == c1) || (r == r2 && c == c2))
                  ? direcoesSeta[_indiceSeta].codigo
                  : grade[r][c],
          ],
      ];
      _qtdAr--;
      _ferramenta = FerramentaBonus.nenhuma;
    });
  }

  void _aviso(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _verVideo(bool isAr) async {
    _aviso('Exibindo vídeo recompensado...');
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => isAr ? _qtdAr++ : _qtdJanela2x++);
    _aviso(isAr ? '+1 Ar-Condicionado liberado!' : '+1 Janela liberada!');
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

  Widget _arvore() => SizedBox(
        width: 56,
        height: 92,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(bottom: 0, child: Container(width: 10, height: 28, color: const Color(0xFF8B5A2B))),
            Positioned(
              bottom: 22,
              child: Container(
                width: 56,
                height: 54,
                decoration: BoxDecoration(color: const Color(0xFF4CAF50), borderRadius: BorderRadius.circular(28)),
              ),
            ),
            Positioned(
              bottom: 34,
              left: 4,
              child: Container(width: 24, height: 24, decoration: const BoxDecoration(color: Color(0xFF66BB6A), shape: BoxShape.circle)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final (pintadas, pintaveis) = _contagem();
    final pct = !_fezPrimeiroDeslize ? 0 : ((pintadas * 100) / pintaveis).round();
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
                      colors: [Color(0xFFBAE6FD), Color(0xFF7DD3FC), Color(0xFF38BDF8)],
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
                            Text('Cap. ${widget.capitulo} • Fase $faseAtual',
                                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
                            IconButton(
                              onPressed: () => _carregarFase(faseAtual),
                              icon: const Icon(Icons.refresh, color: Colors.white, size: 28),
                            ),
                          ],
                        ),
                        SizedBox(
                          width: 240,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: pct / 100,
                              minHeight: 8,
                              backgroundColor: Colors.white.withValues(alpha: 0.45),
                              valueColor: AlwaysStoppedAnimation<Color>(corTinta),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Pintado: $pct%',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (ctx, cns) {
                              final celula = (((cns.maxWidth - 135) / colunas) < ((cns.maxHeight - 90) / linhas)
                                      ? ((cns.maxWidth - 135) / colunas)
                                      : ((cns.maxHeight - 90) / linhas))
                                  .clamp(32.0, 42.0);
                              final wGrade = colunas * celula, hGrade = linhas * celula;
                              final hTelhado = celula * 0.72 + 16;
                              final baseAltura = 10;
                              final topoGradeY = cns.maxHeight - baseAltura - hGrade;
                              final esqGradeX = (cns.maxWidth - wGrade) / 2;

                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapUp: (d) {
                                  if (_ferramenta == FerramentaBonus.nenhuma) return;
                                  final r = ((d.localPosition.dy - topoGradeY) / celula).floor();
                                  final c = ((d.localPosition.dx - esqGradeX) / celula).floor();
                                  _colocarBonus(r, c);
                                },
                                onPanStart: (d) {
                                  if (_ferramenta == FerramentaBonus.nenhuma) {
                                    _inicioToque = d.localPosition;
                                    _moveuNoToque = false;
                                  }
                                },
                                onPanUpdate: (d) {
                                  if (_ferramenta != FerramentaBonus.nenhuma || _moveuNoToque || _inicioToque == null) return;
                                  final delta = d.localPosition - _inicioToque!;
                                  if (delta.distance < 18) return;
                                  _moveuNoToque = true;
                                  delta.dx.abs() > delta.dy.abs()
                                      ? _deslizar(0, delta.dx > 0 ? 1 : -1)
                                      : _deslizar(delta.dy > 0 ? 1 : -1, 0);
                                },
                                onPanEnd: (_) {
                                  _inicioToque = null;
                                  _moveuNoToque = false;
                                },
                                child: Stack(
                                  children: [
                                    Positioned(left: 4, bottom: 0, child: _arvore()),
                                    Positioned(right: 4, bottom: 0, child: _arvore()),
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: Center(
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
                                    ),
                                    if (_ferramenta != FerramentaBonus.nenhuma)
                                      Positioned(
                                        left: esqGradeX,
                                        top: topoGradeY.clamp(hTelhado, cns.maxHeight),
                                        width: wGrade,
                                        height: hGrade,
                                        child: IgnorePointer(
                                          child: Container(
                                            decoration: BoxDecoration(border: Border.all(color: const Color(0xFF16A34A), width: 2)),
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
              Container(width: double.infinity, height: 22, color: const Color(0xFF9CA3AF)),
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
                      decoration: BoxDecoration(color: const Color(0xFFFBBF24), borderRadius: BorderRadius.circular(3)),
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
                onAlternarSeta: () => setState(() => _indiceSeta = (_indiceSeta + 1) % direcoesSeta.length),
                onSelecionarAr: () => _alternarFerramenta(FerramentaBonus.ar, _qtdAr, true),
                onSelecionarJanela2x: () => _alternarFerramenta(FerramentaBonus.janela2x, _qtdJanela2x, false),
                onAbrirFases: () => setState(() => _mostrandoSeletorFases = true),
                onAbrirLoja: () => abrirLojaMenuFase(
                  context: context,
                  moedas: _moedas,
                  qtdAr: _qtdAr,
                  qtdJanela2x: _qtdJanela2x,
                  onAtualizarEstado: (s, a, j) => setState(() {
                    _moedas = s;
                    _qtdAr = a;
                    _qtdJanela2x = j;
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
