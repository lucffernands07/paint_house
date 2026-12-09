import 'package:flutter/material.dart';
import '../capitulos/fase11a20.dart';
import '../capitulos/fase1a10.dart';
import '../widget/cenario.dart';
import '../widget/parede.dart';

enum _Ferramenta { nenhuma, ar, janela2x }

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

  // 0 = direita, 1 = esquerda, 2 = baixo, 3 = cima
  static const List<(int dr, int dc, int codigo, String rotulo)> _direcoesSeta = [
    (0, 1, 50, 'Direita'),
    (0, -1, 51, 'Esquerda'),
    (1, 0, 52, 'Baixo'),
    (-1, 0, 53, 'Cima'),
  ];

  int faseAtual = 1;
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
  _Ferramenta _ferramenta = _Ferramenta.nenhuma;

  @override
  void initState() {
    super.initState();
    _carregarFase(1);
  }

  void _carregarFase(int numeroFase) {
    final faseValida = ((numeroFase - 1) % 10) + 1;
    final mapa = widget.blocoFases == 2
        ? GeradorFase11a20.obterFase(faseValida, linhas: linhas, colunas: colunas)
        : GeradorFase1a10.obterFase(faseValida, linhas: linhas, colunas: colunas);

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
      grade = novaGrade;
      pintado = List.generate(linhas, (_) => List.filled(colunas, false));
      pincelLinha = inicioR;
      pincelColuna = inicioC;
      _fezPrimeiroDeslize = false;
      _ferramenta = _Ferramenta.nenhuma;
    });
  }

  bool _bloqueado(int r, int c) =>
      r < 0 || r >= linhas || c < 0 || c >= colunas || grade[r][c] != 0;

  (int dr, int dc)? _setaAdjacente(int r, int c) {
    for (final dir in _direcoesSeta) {
      final nr = r + dir.dr;
      final nc = c + dir.dc;
      if (nr >= 0 && nr < linhas && nc >= 0 && nc < colunas && grade[nr][nc] == dir.codigo) {
        return (dir.dr, dir.dc);
      }
    }
    return null;
  }

  void _deslizar(int dr, int dc) {
    int r = pincelLinha;
    int c = pincelColuna;
    int dirAtualDr = dr;
    int dirAtualDc = dc;
    bool andou = false;
    int segurancaEmpurroes = 0;

    if (!_fezPrimeiroDeslize && !_bloqueado(r, c)) {
      pintado[r][c] = true;
      _fezPrimeiroDeslize = true;
    }

    while (segurancaEmpurroes < 12) {
      bool moveuNesseTrecho = false;
      while (!_bloqueado(r + dirAtualDr, c + dirAtualDc)) {
        r += dirAtualDr;
        c += dirAtualDc;
        pintado[r][c] = true;
        andou = true;
        moveuNesseTrecho = true;
      }

      // Se bateu num obstáculo/borda e está encostado num ar-condicionado com seta,
      // empurra a tinta na direção da seta (evitando repetir a mesma direção sem andar)
      final proxSeta = _setaAdjacente(r, c);
      if (proxSeta != null &&
          (proxSeta.$1 != dirAtualDr || proxSeta.$2 != dirAtualDc) &&
          !_bloqueado(r + proxSeta.$1, c + proxSeta.$2)) {
        dirAtualDr = proxSeta.$1;
        dirAtualDc = proxSeta.$2;
        segurancaEmpurroes++;
        continue;
      }

      if (!moveuNesseTrecho && segurancaEmpurroes == 0) break;
      break;
    }

    if (!andou) return;
    setState(() {
      pincelLinha = r;
      pincelColuna = c;
    });

    if (_contagemPintura().$1 >= _contagemPintura().$2) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        _moedas += 15;
        _carregarFase(faseAtual + 1);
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
    final isAr = _ferramenta == _Ferramenta.ar;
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

    final codigo = isAr ? _direcoesSeta[_indiceSeta].codigo : 7;
    setState(() {
      grade[r1][c1] = codigo;
      grade[r2][c2] = codigo;
      if (isAr) {
        _qtdAr--;
      } else {
        _qtdJanela2x--;
      }
      _ferramenta = _Ferramenta.nenhuma;
    });
  }

  void _aviso(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _verVideo(bool isAr) async {
    _aviso('Exibindo vídeo recompensado...');
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      if (isAr) {
        _qtdAr++;
      } else {
        _qtdJanela2x++;
      }
    });
    _aviso(isAr ? '+1 Ar-Condicionado liberado!' : '+1 Janela Dupla liberada!');
  }

  void _alternarFerramenta(_Ferramenta alvo, int qtd, bool isAr) {
    if (_ferramenta == alvo) {
      setState(() => _ferramenta = _Ferramenta.nenhuma);
    } else if (qtd > 0) {
      setState(() => _ferramenta = alvo);
    } else {
      _verVideo(isAr);
    }
  }

  void _abrirLoja() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF374151),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          void comprar(int preco, VoidCallback darItem) {
            if (_moedas < preco) return;
            setState(() {
              _moedas -= preco;
              darItem();
            });
            setModal(() {});
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Loja de Objetos',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Moedas: $_moedas',
                      style: const TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _cardLoja('Ar-Condicionado (2 blocos)', _qtdAr, 25,
                    () => comprar(25, () => _qtdAr++), () async {
                  Navigator.pop(ctx);
                  await _verVideo(true);
                }),
                const SizedBox(height: 8),
                _cardLoja('Janela Dupla (2 blocos)', _qtdJanela2x, 20,
                    () => comprar(20, () => _qtdJanela2x++), () async {
                  Navigator.pop(ctx);
                  await _verVideo(false);
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _cardLoja(
    String titulo,
    int qtd,
    int preco,
    VoidCallback onComprar,
    VoidCallback onVideo,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF4B5563),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                Text('Disponível: $qtd', style: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 12)),
              ],
            ),
          ),
          ElevatedButton(onPressed: _moedas >= preco ? onComprar : null, child: Text('$preco m')),
          const SizedBox(width: 6),
          FilledButton.tonal(onPressed: onVideo, child: const Text('Vídeo +1')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pct = _percentualPintado();
    final corTinta = CenarioTema.porCapitulo(widget.capitulo).corTintaPadrao;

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
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF222831)),
                  ),
                  IconButton(
                    onPressed: () => _carregarFase(faseAtual),
                    icon: const Icon(Icons.refresh, color: Color(0xFF222831)),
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
                    backgroundColor: Colors.white.withValues(alpha: 0.55),
                    valueColor: AlwaysStoppedAnimation<Color>(corTinta),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pintado: $pct%',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF222831)),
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
                        if (_ferramenta == _Ferramenta.nenhuma) return;
                        final esqX = (constraints.maxWidth - larguraGrade) / 2;
                        _colocarBonus(
                          ((d.localPosition.dy - topoGradeY) / celula).floor(),
                          ((d.localPosition.dx - esqX) / celula).floor(),
                        );
                      },
                      onPanStart: (d) {
                        if (_ferramenta != _Ferramenta.nenhuma) return;
                        _inicioToque = d.localPosition;
                        _moveuNoToque = false;
                      },
                      onPanUpdate: (d) {
                        if (_ferramenta != _Ferramenta.nenhuma || _moveuNoToque || _inicioToque == null) return;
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
                          if (_ferramenta != _Ferramenta.nenhuma)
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
              Container(
                width: double.infinity,
                color: const Color(0xFF4B5563),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_ferramenta != _Ferramenta.nenhuma)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Toque na grade', style: TextStyle(color: Colors.white, fontSize: 12)),
                          TextButton(
                            onPressed: () => setState(() => _horizontal = !_horizontal),
                            child: Text(
                              _horizontal ? 'Horizontal' : 'Vertical',
                              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 12),
                            ),
                          ),
                          if (_ferramenta == _Ferramenta.ar)
                            TextButton(
                              onPressed: () => setState(
                                () => _indiceSeta = (_indiceSeta + 1) % _direcoesSeta.length,
                              ),
                              child: Text(
                                'Seta: ${_direcoesSeta[_indiceSeta].rotulo}',
                                style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _btnMenu('icons/bonus-object.png', Icons.ac_unit, 'Ar ($_qtdAr)',
                            _ferramenta == _Ferramenta.ar, () => _alternarFerramenta(_Ferramenta.ar, _qtdAr, true)),
                        _btnMenu(null, Icons.window, 'Janela 2x ($_qtdJanela2x)',
                            _ferramenta == _Ferramenta.janela2x,
                            () => _alternarFerramenta(_Ferramenta.janela2x, _qtdJanela2x, false)),
                        _btnMenu(null, Icons.storefront, 'Loja ($_moedas)', false, _abrirLoja),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btnMenu(String? img, IconData icone, String rotulo, bool ativo, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: ativo ? const Color(0xFF1F2937) : const Color(0xFF6B7280),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: ativo ? const Color(0xFFFBBF24) : const Color(0xFF9CA3AF),
            width: ativo ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (img != null)
              Image.network(img, width: 22, height: 22, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(icone, color: Colors.white, size: 20))
            else
              Icon(icone, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(rotulo, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
