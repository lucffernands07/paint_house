import 'dart:convert';
import 'dart:html' as html;
import 'dart:math';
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
  static const String _chaveSave = 'paint_house_save_v1';
  final Random _rng = Random();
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
  final Set<String> _bonusGratisUsado = {};
  final Set<(int, int)> _celulasBonus = {};

  @override
  void initState() {
    super.initState();
    _lerProgresso();
    _carregarFase(_maiorFaseLiberada);
  }

  void _lerProgresso() {
    try {
      final raw = html.window.localStorage[_chaveSave];
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _maiorFaseLiberada = (map['maiorFase'] as int? ?? 1).clamp(1, 28);
      _moedas = map['moedas'] as int? ?? 50;
      _estrelasPorFase
        ..clear()
        ..addAll({
          for (final e in ((map['estrelas'] as Map<String, dynamic>?) ?? {}).entries)
            if (int.tryParse(e.key) != null && e.value is int) int.parse(e.key): e.value as int,
        });
      _bonusGratisUsado
        ..clear()
        ..addAll(((map['bonusUsado'] as List<dynamic>?) ?? const []).map((e) => e.toString()));
    } catch (_) {}
  }

  void _salvarProgresso() {
    try {
      html.window.localStorage[_chaveSave] = jsonEncode({
        'maiorFase': _maiorFaseLiberada,
        'moedas': _moedas,
        'estrelas': {for (final e in _estrelasPorFase.entries) '${e.key}': e.value},
        'bonusUsado': _bonusGratisUsado.toList(),
      });
    } catch (_) {}
  }

  bool _ehArCodigo(int v) => v == 5 || (v >= 50 && v <= 53);

  List<List<int>> _mapaFase(int fase) {
    final gNum = ((fase - 1) % 10) + 1;
    final base = (widget.blocoFases == 2 || fase > 10)
        ? GeradorFase11a20.obterFase(gNum, linhas: linhas, colunas: colunas)
        : GeradorFase1a10.obterFase(gNum, linhas: linhas, colunas: colunas);
    final g = List.generate(linhas, (r) => List.generate(colunas, (c) {
      final v = (r < base.length && c < base[r].length) ? base[r][c] : 0;
      return _ehArCodigo(v) ? 0 : v;
    }));
    if (fase > 1 && fase.isEven) {
      for (int r = 0; r < linhas; r++) {
        for (int c = 0; c < colunas ~/ 2; c++) {
          final esp = colunas - 1 - c, tmp = g[r][c];
          g[r][c] = g[r][esp];
          g[r][esp] = tmp;
        }
      }
    }
    if (fase > 1) {
      final er = (fase * 2) % (linhas - 2) + 1, ec = (fase * 3) % (colunas - 2) + 1;
      if (g[er][ec] == 0) g[er][ec] = 3;
    }
    return g;
  }

  void _sortearBonusFase() {
    _indiceSeta = direcoesSeta.length > 1
        ? (() {
            final i = _rng.nextInt(direcoesSeta.length);
            return i == _indiceSeta ? (i + 1) % direcoesSeta.length : i;
          })()
        : 0;
    _horizontal = true;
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
      if (f > _maiorFaseLiberada) {
        _maiorFaseLiberada = f;
        _salvarProgresso();
      }
      grade = g;
      pintado = List.generate(linhas, (_) => List.filled(colunas, false));
      pincelLinha = ir;
      pincelColuna = ic;
      _fezPrimeiroDeslize = false;
      _ferramenta = FerramentaBonus.nenhuma;
      _mostrandoConclusao = false;
      _mostrandoSeletorFases = false;
      _celulasBonus.clear();
      _sortearBonusFase();
      _qtdAr = _bonusGratisUsado.contains('$f:ar') ? 0 : 1;
      _qtdJanela2x = _bonusGratisUsado.contains('$f:janela') ? 0 : 1;
    });
  }

  bool _bloqueado(int r, int c) => r < 0 || r >= linhas || c < 0 || c >= colunas || grade[r][c] != 0;

  bool _encostaEmFixo(Set<(int, int)> ocupadas) {
    for (final (r, c) in ocupadas) {
      for (final (dr, dc) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
        final nr = r + dr, nc = c + dc;
        if (ocupadas.contains((nr, nc)) || _celulasBonus.contains((nr, nc))) continue;
        if (nr >= 0 && nr < linhas && nc >= 0 && nc < colunas && grade[nr][nc] != 0) return true;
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
      final seta = direcoesSeta.firstWhere((d) => d.codigo == cod, orElse: () => direcoesSeta.first);
      var blocos = <(int, int)>[(arR, arC)];
      for (final (bDr, bDc) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
        final br = arR + bDr, bc = arC + bDc;
        if (br >= 0 && br < linhas && bc >= 0 && bc < colunas && grade[br][bc] == cod) {
          blocos.add((br, bc));
          break;
        }
      }
      int endR = arR, endC = arC;
      for (final (br, bc) in blocos) {
        final candR = br + seta.dr, candC = bc + seta.dc;
        if (candR >= 0 && candR < linhas && candC >= 0 && candC < colunas && !_bloqueado(candR, candC)) {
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
      _salvarProgresso();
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
    final r2 = isAr && !_horizontal ? r1 + 1 : r1;
    final c2 = isAr && _horizontal ? c1 + 1 : c1;
    final ocupadas = isAr ? {(r1, c1), (r2, c2)} : {(r1, c1)};
    if ((isAr ? _qtdAr : _qtdJanela2x) <= 0 || r1 < 0 || c1 < 0 || r2 >= linhas || c2 >= colunas) {
      _aviso('Sem espaço livre nessa posição.');
      return;
    }
    for (final (r, c) in ocupadas) {
      if (grade[r][c] != 0 || (r == pincelLinha && c == pincelColuna)) {
        _aviso('Escolha células livres sem o pincel.');
        return;
      }
    }
    if (_encostaEmFixo(ocupadas)) {
      _aviso('Só pode encostar em outro bônus.');
      return;
    }
    final cod = isAr ? direcoesSeta[_indiceSeta % direcoesSeta.length].codigo : 2;
    setState(() {
      grade = [
        for (int r = 0; r < linhas; r++) [for (int c = 0; c < colunas; c++) ocupadas.contains((r, c)) ? cod : grade[r][c]],
      ];
      _celulasBonus.addAll(ocupadas);
      _ferramenta = FerramentaBonus.nenhuma;
      if (isAr) {
        _qtdAr--;
        _bonusGratisUsado.add('$faseAtual:ar');
      } else {
        _qtdJanela2x--;
        _bonusGratisUsado.add('$faseAtual:janela');
      }
    });
    _salvarProgresso();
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
    final (pintadas, pintaveis) = _contagem();
    final pct = !_fezPrimeiroDeslize ? 0 : ((pintadas * 100) / pintaveis).round();
    final corTinta = CenarioTema.porCapitulo(widget.capitulo).corTintaPadrao;

    return Scaffold(
      body: Stack(children: [
        Column(children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color(0xFFBAE6FD), Color(0xFF7DD3FC), Color(0xFF38BDF8)]),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    IconButton(onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28)),
                    Text('Cap. ${widget.capitulo} • Fase $faseAtual',
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
                    IconButton(onPressed: () => _carregarFase(faseAtual),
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
                      final topoGradeY = cns.maxHeight - 10.0 - hGrade;
                      final esqGradeX = (cns.maxWidth - wGrade) / 2;

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (d) {
                          if (_ferramenta != FerramentaBonus.nenhuma) {
                            _colocarBonus(((d.localPosition.dy - topoGradeY) / celula).floor(),
                                ((d.localPosition.dx - esqGradeX) / celula).floor());
                          }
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
                          if (_ferramenta != FerramentaBonus.nenhuma)
                            Positioned(
                              left: esqGradeX,
                              top: topoGradeY.clamp(celula * 0.72 + 16, cns.maxHeight),
                              width: wGrade,
                              height: hGrade,
                              child: IgnorePointer(
                                child: Container(
                                    decoration: BoxDecoration(border: Border.all(color: const Color(0xFF16A34A), width: 2))),
                              ),
                            ),
                        ]),
                      );
                    }),
                  ),
                ]),
              ),
            ),
          ),
          const ColoredBox(color: Color(0xFF9CA3AF), child: SizedBox(width: double.infinity, height: 22)),
          ColoredBox(
            color: const Color(0xFF374151),
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (_) => DecoratedBox(
                  decoration: BoxDecoration(color: const Color(0xFFFBBF24), borderRadius: BorderRadius.circular(3)),
                  child: const SizedBox(width: 34, height: 6),
                )),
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
                _salvarProgresso();
              }),
              onVerVideo: _verVideo,
            ),
          ),
        ]),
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
      ]),
    );
  }
}
