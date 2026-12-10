import 'dart:math';
import 'package:flutter/material.dart';
import '../capitulos/fase11a20.dart';
import '../capitulos/fase1a10.dart';
import '../services/bonus_regras.dart';
import '../services/save_local.dart';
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
  final _rng = Random();
  int faseAtual = 1, _maiorFase = 1, _moedas = 50, _qtdAr = 1, _qtdJanela = 1, _indiceSeta = 0;
  int _ganhoUltima = 15, pincelLinha = 0, pincelColuna = 0;
  late List<List<int>> grade;
  late List<List<bool>> pintado;
  bool _primeiroDeslize = false, _horizontal = true, _moveu = false, _fimFase = false, _seletor = false;
  Offset? _inicioToque;
  FerramentaBonus _ferramenta = FerramentaBonus.nenhuma, _arrastando = FerramentaBonus.nenhuma;
  (int, int)? _alvo;
  final Map<int, int> _estrelas = {};
  final Set<String> _usados = {}, _bonusGrade = {};

  @override
  void initState() {
    super.initState();
    final m = SaveLocal.carregar();
    _maiorFase = (m['maiorFase'] as int? ?? 1).clamp(1, 28);
    _moedas = m['moedas'] as int? ?? 50;
    _estrelas.addAll({
      for (final e in ((m['estrelas'] as Map<String, dynamic>?) ?? {}).entries)
        if (int.tryParse(e.key) != null && e.value is int) int.parse(e.key): e.value as int,
    });
    _usados.addAll(((m['bonusUsado'] as List<dynamic>?) ?? const []).map((e) => '$e'));
    _carregarFase(_maiorFase);
  }

  void _salvar() => SaveLocal.salvar(maiorFase: _maiorFase, moedas: _moedas, estrelas: _estrelas, bonusUsado: _usados);
  FerramentaBonus get _ativo => _arrastando != FerramentaBonus.nenhuma ? _arrastando : _ferramenta;
  bool _bloq(int r, int c) => r < 0 || r >= linhas || c < 0 || c >= colunas || grade[r][c] != 0;
  void _aviso(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  void _limparArrasto() => setState(() {
        _arrastando = FerramentaBonus.nenhuma;
        _alvo = null;
      });

  String? _erroNoAlvo(FerramentaBonus f, int r1, int c1) => BonusRegras.validar(
        ferramenta: f,
        r1: r1,
        c1: c1,
        linhas: linhas,
        colunas: colunas,
        qtdDisponivel: f == FerramentaBonus.ar ? _qtdAr : _qtdJanela,
        grade: grade,
        pincelLinha: pincelLinha,
        pincelColuna: pincelColuna,
        bonusGrade: _bonusGrade,
      );

  List<List<int>> _mapaFase(int fase) {
    final gNum = ((fase - 1) % 10) + 1;
    final base = (widget.blocoFases == 2 || fase > 10)
        ? GeradorFase11a20.obterFase(gNum, linhas: linhas, colunas: colunas)
        : GeradorFase1a10.obterFase(gNum, linhas: linhas, colunas: colunas);
    final g = [
      for (int r = 0; r < linhas; r++)
        [
          for (int c = 0; c < colunas; c++)
            ((r < base.length && c < base[r].length) ? base[r][c] : 0)
                .let((v) => v == 5 || (v >= 50 && v <= 53) ? 0 : v)
        ]
    ];
    if (fase > 1 && fase.isEven) {
      for (int r = 0; r < linhas; r++) {
        for (int c = 0; c < colunas ~/ 2; c++) {
          final e = colunas - 1 - c, t = g[r][c];
          g[r][c] = g[r][e];
          g[r][e] = t;
        }
      }
    }
    if (fase > 1) {
      final er = (fase * 2) % (linhas - 2) + 1, ec = (fase * 3) % (colunas - 2) + 1;
      if (g[er][ec] == 0) g[er][ec] = 3;
    }
    return g;
  }

  void _carregarFase(int numero) {
    final f = ((numero - 1) % 28) + 1, g = _mapaFase(f);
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
      if (f > _maiorFase) {
        _maiorFase = f;
        _salvar();
      }
      grade = g;
      pintado = List.generate(linhas, (_) => List.filled(colunas, false));
      pincelLinha = ir;
      pincelColuna = ic;
      _primeiroDeslize = false;
      _ferramenta = FerramentaBonus.nenhuma;
      _arrastando = FerramentaBonus.nenhuma;
      _alvo = null;
      _fimFase = false;
      _seletor = false;
      _bonusGrade.clear();
      _indiceSeta = direcoesSeta.length > 1 ? ((_rng.nextInt(direcoesSeta.length) + 1) % direcoesSeta.length) : 0;
      _horizontal = true;
      _qtdAr = _usados.contains('$f:ar') ? 0 : 1;
      _qtdJanela = _usados.contains('$f:janela') ? 0 : 1;
    });
  }

  (int, int, int, int)? _arVizinho(int r, int c) {
    for (final (vDr, vDc) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
      final arR = r + vDr, arC = c + vDc;
      if (arR < 0 || arR >= linhas || arC < 0 || arC >= colunas) continue;
      final cod = grade[arR][arC];
      if (cod < 50 || cod > 53) continue;
      final seta = direcoesSeta.firstWhere((d) => d.codigo == cod, orElse: () => direcoesSeta.first);
      final blocos = <(int, int)>[(arR, arC)];
      for (final (bDr, bDc) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
        final br = arR + bDr, bc = arC + bDc;
        if (br >= 0 && br < linhas && bc >= 0 && bc < colunas && grade[br][bc] == cod) {
          blocos.add((br, bc));
          break;
        }
      }
      int endR = arR, endC = arC;
      for (final (br, bc) in blocos) {
        final nr = br + seta.dr, nc = bc + seta.dc;
        if (nr >= 0 && nr < linhas && nc >= 0 && nc < colunas && !_bloq(nr, nc)) {
          endR = br;
          endC = bc;
          break;
        }
      }
      return (seta.dr, seta.dc, endR, endC);
    }
    return null;
  }

  void _deslizar(int dr, int dc) {
    if (_fimFase || _seletor) return;
    int r = pincelLinha, c = pincelColuna, dDr = dr, dDc = dc, saltos = 0;
    bool andou = false;
    if (!_primeiroDeslize && !_bloq(r, c)) {
      pintado[r][c] = true;
      _primeiroDeslize = true;
    }
    while (saltos < 8) {
      bool moveu = false;
      while (!_bloq(r + dDr, c + dDc)) {
        r += dDr;
        c += dDc;
        pintado[r][c] = true;
        andou = true;
        moveu = true;
      }
      final ar = _arVizinho(r, c);
      if (ar != null) {
        final (sDr, sDc, fimR, fimC) = ar, sr = fimR + sDr, sc = fimC + sDc;
        if (!_bloq(sr, sc) && (sr != r || sc != c)) {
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
    final (p, t) = _contagem();
    if (p >= t) {
      _moedas += 15;
      _ganhoUltima = 15;
      _estrelas[faseAtual] = 3;
      if (faseAtual < 28 && faseAtual + 1 > _maiorFase) _maiorFase = faseAtual + 1;
      _salvar();
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) setState(() => _fimFase = true);
      });
    }
  }

  (int, int) _contagem() {
    int t = 0, p = 0;
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (grade[r][c] == 0) {
          t++;
          if (pintado[r][c]) p++;
        }
      }
    }
    return (p, t == 0 ? 1 : t);
  }

  void _colocarBonus(int r1, int c1, {FerramentaBonus? f}) {
    final tool = f ?? _ativo;
    if (tool == FerramentaBonus.nenhuma) return;
    final erro = _erroNoAlvo(tool, r1, c1);
    if (erro != null) {
      _limparArrasto();
      _aviso(erro);
      return;
    }
    final isAr = tool == FerramentaBonus.ar, ocp = BonusRegras.ocupadas(tool, r1, c1);
    final cod = isAr ? direcoesSeta[_indiceSeta % direcoesSeta.length].codigo : 2;
    setState(() {
      grade = BonusRegras.aplicarNaGrade(grade: grade, celulas: ocp, codigo: cod);
      _bonusGrade.addAll(ocp);
      _ferramenta = FerramentaBonus.nenhuma;
      _arrastando = FerramentaBonus.nenhuma;
      _alvo = null;
      if (isAr) {
        _qtdAr--;
        _usados.add('$faseAtual:ar');
      } else {
        _qtdJanela--;
        _usados.add('$faseAtual:janela');
      }
    });
    _salvar();
  }

  Future<void> _verVideo(bool isAr) async {
    _aviso('Exibindo vídeo recompensado...');
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => isAr ? _qtdAr++ : _qtdJanela++);
    _aviso(isAr ? '+1 Ar-Condicionado liberado!' : '+1 Janela liberada!');
  }

  void _alternar(FerramentaBonus alvo, int qtd, bool isAr) {
    if (_ferramenta == alvo) {
      _limparArrasto();
      setState(() => _ferramenta = FerramentaBonus.nenhuma);
    } else if (qtd > 0) {
      setState(() => _ferramenta = alvo);
    } else {
      _verVideo(isAr);
    }
  }

  void _atualizarAlvo(FerramentaBonus tipo, (int, int) cel) => setState(() {
        _arrastando = tipo;
        _alvo = (cel.$1 >= 0 && cel.$1 < linhas && cel.$2 >= 0 && cel.$2 < colunas) ? cel : null;
      });

  Widget _arvore() => const SizedBox(
        width: 56,
        height: 92,
        child: Stack(alignment: Alignment.bottomCenter, children: [
          Positioned(bottom: 0, child: ColoredBox(color: Color(0xFF8B5A2B), child: SizedBox(width: 10, height: 28))),
          Positioned(
            bottom: 22,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFF4CAF50), borderRadius: BorderRadius.all(Radius.circular(28))),
              child: SizedBox(width: 56, height: 54),
            ),
          ),
          Positioned(
            bottom: 34,
            left: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFF66BB6A), shape: BoxShape.circle),
              child: SizedBox(width: 24, height: 24),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final (p, t) = _contagem();
    final pct = !_primeiroDeslize ? 0 : ((p * 100) / t).round();
    final corTinta = CenarioTema.porCapitulo(widget.capitulo).corTintaPadrao;
    final ativo = _ativo;

    return Scaffold(
      body: Stack(children: [
        Column(children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFBAE6FD), Color(0xFF7DD3FC), Color(0xFF38BDF8)]),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28)),
                    Text('Cap. ${widget.capitulo} • Fase $faseAtual',
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
                    IconButton(
                        onPressed: () => _carregarFase(faseAtual),
                        icon: const Icon(Icons.refresh, color: Colors.white, size: 28)),
                  ]),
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
                    child: LayoutBuilder(builder: (ctx, cns) {
                      final celula = (((cns.maxWidth - 135) / colunas) < ((cns.maxHeight - 90) / linhas)
                              ? ((cns.maxWidth - 135) / colunas)
                              : ((cns.maxHeight - 90) / linhas))
                          .clamp(32.0, 42.0);
                      final wGrade = colunas * celula, hGrade = linhas * celula;
                      final topoY = cns.maxHeight - 10.0 - hGrade, esqX = (cns.maxWidth - wGrade) / 2;
                      (int, int) celLocal(Offset p) =>
                          (((p.dy - topoY) / celula).floor(), ((p.dx - esqX) / celula).floor());
                      (int, int) celGlobal(Offset p) =>
                          celLocal((ctx.findRenderObject() as RenderBox?)?.globalToLocal(p) ?? p);

                      return DragTarget<FerramentaBonus>(
                        onWillAcceptWithDetails: (d) {
                          _atualizarAlvo(d.data, celGlobal(d.offset));
                          return true;
                        },
                        onMove: (d) => _atualizarAlvo(d.data, celGlobal(d.offset)),
                        onLeave: (_) => setState(() => _alvo = null),
                        onAcceptWithDetails: (d) => _colocarBonus(
                            (_alvo ?? celGlobal(d.offset)).$1, (_alvo ?? celGlobal(d.offset)).$2,
                            f: d.data),
                        builder: (_, __, ___) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (d) {
                            if (ativo != FerramentaBonus.nenhuma) {
                              final c = celLocal(d.localPosition);
                              _colocarBonus(c.$1, c.$2, f: ativo);
                            }
                          },
                          onPanStart: (d) {
                            if (ativo == FerramentaBonus.nenhuma) {
                              _inicioToque = d.localPosition;
                              _moveu = false;
                              return;
                            }
                            _atualizarAlvo(ativo, celLocal(d.localPosition));
                          },
                          onPanUpdate: (d) {
                            if (ativo != FerramentaBonus.nenhuma) {
                              _atualizarAlvo(ativo, celLocal(d.localPosition));
                              return;
                            }
                            if (_moveu || _inicioToque == null) return;
                            final delta = d.localPosition - _inicioToque!;
                            if (delta.distance < 18) return;
                            _moveu = true;
                            delta.dx.abs() > delta.dy.abs()
                                ? _deslizar(0, delta.dx > 0 ? 1 : -1)
                                : _deslizar(delta.dy > 0 ? 1 : -1, 0);
                          },
                          onPanEnd: (d) {
                            if (ativo != FerramentaBonus.nenhuma) {
                              final c = _alvo ?? celLocal(d.localPosition);
                              _colocarBonus(c.$1, c.$2, f: ativo);
                              return;
                            }
                            _inicioToque = null;
                            _moveu = false;
                          },
                          child: Stack(children: [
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
                            if (ativo != FerramentaBonus.nenhuma) ...[
                              Positioned(
                                left: esqX,
                                top: topoY.clamp(celula * 0.72 + 16, cns.maxHeight),
                                width: wGrade,
                                height: hGrade,
                                child: IgnorePointer(
                                  child: Container(
                                      decoration:
                                          BoxDecoration(border: Border.all(color: const Color(0xFF16A34A), width: 2))),
                                ),
                              ),
                              if (_alvo != null) ...[
                                () {
                                  final (r1, c1) = _alvo!;
                                  final ok = _erroNoAlvo(ativo, r1, c1) == null;
                                  return Positioned(
                                    left: esqX + c1 * celula,
                                    top: topoY + r1 * celula,
                                    width: (ativo == FerramentaBonus.ar ? 2 : 1) * celula,
                                    height: celula,
                                    child: IgnorePointer(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: (ok ? const Color(0xFF22C55E) : const Color(0xFFEF4444))
                                              .withValues(alpha: 0.35),
                                          border: Border.all(
                                              color: ok ? const Color(0xFF15803D) : const Color(0xFFB91C1C), width: 2),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                      ),
                                    ),
                                  );
                                }(),
                              ],
                            ],
                          ]),
                        ),
                      );
                    }),
                  ),
                ]),
              ),
            ),
          ),
          _rodapeRua(ativo),
        ]),
        ..._overlays(),
      ]),
    );
  }

  Widget _rodapeRua(FerramentaBonus ativo) => Column(mainAxisSize: MainAxisSize.min, children: [
        const ColoredBox(color: Color(0xFF9CA3AF), child: SizedBox(width: double.infinity, height: 22)),
        ColoredBox(
          color: const Color(0xFF374151),
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                6,
                (_) => DecoratedBox(
                  decoration: BoxDecoration(color: const Color(0xFFFBBF24), borderRadius: BorderRadius.circular(3)),
                  child: const SizedBox(width: 34, height: 6),
                ),
              ),
            ),
          ),
        ),
        MenuFase(
          moedas: _moedas,
          qtdAr: _qtdAr,
          qtdJanela2x: _qtdJanela,
          horizontal: _horizontal,
          indiceSeta: _indiceSeta,
          ferramenta: ativo,
          onAlternarOrientacao: () => setState(() => _horizontal = !_horizontal),
          onAlternarSeta: () => setState(() => _indiceSeta = (_indiceSeta + 1) % direcoesSeta.length),
          onSelecionarAr: () => _alternar(FerramentaBonus.ar, _qtdAr, true),
          onSelecionarJanela2x: () => _alternar(FerramentaBonus.janela2x, _qtdJanela, false),
          onAbrirFases: () => setState(() => _seletor = true),
          onAbrirLoja: () => abrirLojaMenuFase(
            context: context,
            moedas: _moedas,
            qtdAr: _qtdAr,
            qtdJanela2x: _qtdJanela,
            onAtualizarEstado: (s, a, j) {
              setState(() {
                _moedas = s;
                _qtdAr = a;
                _qtdJanela = j;
              });
              _salvar();
            },
            onVerVideo: _verVideo,
          ),
          onArrastarAtualizar: (tipo, pos) {
            final local = (context.findRenderObject() as RenderBox?)?.globalToLocal(pos) ?? pos;
            _atualizarAlvo(tipo, (((local.dy - 120) / 38).floor(), ((local.dx - 60) / 38).floor()));
          },
          onArrastarSoltar: (tipo, _) {
            if (_alvo != null) _colocarBonus(_alvo!.$1, _alvo!.$2, f: tipo);
          },
          onArrastarCancelar: _limparArrasto,
        ),
      ]);

  List<Widget> _overlays() => [
        if (_fimFase)
          Positioned.fill(
            child: TelaConclusaoFase(
              faseConcluida: faseAtual,
              estrelas: _estrelas[faseAtual] ?? 3,
              moedasGanhas: _ganhoUltima,
              moedasTotais: _moedas,
              onProximaFase: () => _carregarFase(faseAtual + 1),
              onRepetir: () => _carregarFase(faseAtual),
              onVoltarInicio: () => Navigator.pop(context),
            ),
          ),
        if (_seletor)
          Positioned.fill(
            child: TelaSelecaoFases(
              faseAtual: faseAtual,
              maiorFaseLiberada: _maiorFase,
              estrelasPorFase: _estrelas,
              onSelecionarFase: _carregarFase,
              onFechar: () => setState(() => _seletor = false),
            ),
          ),
      ];
}

extension _Let<T> on T {
  R let<R>(R Function(T) fn) => fn(this);
}
