import 'package:flutter/material.dart';
import '../capitulos/fase1a10.dart';
import '../capitulos/fase11a20.dart';
import '../widget/cenario.dart';
import '../widget/parede.dart';

class GameScreen extends StatefulWidget {
  final int capitulo;
  final int blocoInicial;

  const GameScreen({
    super.key,
    required this.capitulo,
    required this.blocoInicial,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int _faseAtual;
  late int _linhas;
  late int _colunas;
  late int _inicioLinha;
  late int _inicioColuna;
  late List<ObstaculoFase11a20> _obstaculos;
  double _progresso = 0.0;
  int _seedContador = 0;

  @override
  void initState() {
    super.initState();
    _faseAtual = widget.blocoInicial == 1 ? 11 : 1;
    _carregarDadosFase();
  }

  void _carregarDadosFase() {
    _progresso = 0.0;
    final capituloEfetivo = widget.capitulo + _seedContador;

    if (_faseAtual <= 10) {
      final f = GeradorFase1a10.gerar(numeroFase: _faseAtual, capitulo: capituloEfetivo);
      _linhas = f.linhas;
      _colunas = f.colunas;
      _inicioLinha = f.inicioLinha;
      _inicioColuna = f.inicioColuna;
      _obstaculos = f.obstaculos
          .map(
            (o) => ObstaculoFase11a20(
              tipo: o.tipo == TipoObstaculo.porta
                  ? TipoObstaculo11a20.porta
                  : TipoObstaculo11a20.janela,
              linha: o.linha,
              coluna: o.coluna,
              largura: o.largura,
              altura: o.altura,
            ),
          )
          .toList();
    } else {
      final f = GeradorFase11a20.gerar(numeroFase: _faseAtual, capitulo: capituloEfetivo);
      _linhas = f.linhas;
      _colunas = f.colunas;
      _inicioLinha = f.inicioLinha;
      _inicioColuna = f.inicioColuna;
      _obstaculos = f.obstaculos;
    }
  }

  void _reiniciarFase() {
    setState(() {
      _seedContador++;
      _carregarDadosFase();
    });
  }

  void _proximaFase() {
    setState(() {
      _faseAtual = _faseAtual < 20 ? _faseAtual + 1 : 1;
      _seedContador = 0;
      _carregarDadosFase();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = CenarioTema.porCapitulo(widget.capitulo);
    final faseCompleta = _progresso >= 0.999;

    return Scaffold(
      body: CenarioWidget(
        capitulo: widget.capitulo,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                    Text(
                      'Cap. ${widget.capitulo} • Fase $_faseAtual',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _reiniciarFase,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: _progresso),
                const SizedBox(height: 6),
                Text(
                  'Pintado: ${(_progresso * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                ParedeWidget(
                  linhas: _linhas,
                  colunas: _colunas,
                  inicioLinha: _inicioLinha,
                  inicioColuna: _inicioColuna,
                  corTinta: tema.corTintaPadrao,
                  obstaculos: _obstaculos,
                  aoAtualizarProgresso: (pct) {
                    if ((_progresso - pct).abs() > 0.0001 && mounted) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _progresso = pct);
                      });
                    }
                  },
                ),
                const Spacer(),
                if (faseCompleta)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _proximaFase,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Próxima Fase', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}