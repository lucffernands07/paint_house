import 'package:flutter/material.dart';
import '../capitulos/fase11a20.dart';

class ParedeWidget extends StatefulWidget {
  final int linhas;
  final int colunas;
  final int inicioLinha;
  final int inicioColuna;
  final Color corTinta;
  final List<ObstaculoFase11a20> obstaculos;
  final ValueChanged<double>? aoAtualizarProgresso;

  const ParedeWidget({
    super.key,
    required this.linhas,
    required this.colunas,
    required this.inicioLinha,
    required this.inicioColuna,
    required this.corTinta,
    required this.obstaculos,
    this.aoAtualizarProgresso,
  });

  @override
  State<ParedeWidget> createState() => _ParedeWidgetState();
}

class _ParedeWidgetState extends State<ParedeWidget> {
  late List<List<bool>> _bloqueado;
  late List<List<bool>> _pintado;
  late int _pincelLinha;
  late int _pincelColuna;
  Offset? _inicioToque;

  @override
  void initState() {
    super.initState();
    _inicializarGrade(notificarPai: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _emitirProgresso();
    });
  }

  @override
  void didUpdateWidget(covariant ParedeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.linhas != widget.linhas ||
        oldWidget.colunas != widget.colunas ||
        oldWidget.inicioLinha != widget.inicioLinha ||
        oldWidget.inicioColuna != widget.inicioColuna ||
        oldWidget.obstaculos != widget.obstaculos) {
      _inicializarGrade(notificarPai: false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _emitirProgresso();
      });
    }
  }

  void _inicializarGrade({required bool notificarPai}) {
    _bloqueado = List.generate(widget.linhas, (_) => List.filled(widget.colunas, false));
    _pintado = List.generate(widget.linhas, (_) => List.filled(widget.colunas, false));

    for (final obs in widget.obstaculos) {
      for (int r = obs.linha; r < obs.linha + obs.altura; r++) {
        for (int c = obs.coluna; c < obs.coluna + obs.largura; c++) {
          if (r >= 0 && c >= 0 && r < widget.linhas && c < widget.colunas) {
            _bloqueado[r][c] = true;
          }
        }
      }
    }

    _pincelLinha = widget.inicioLinha;
    _pincelColuna = widget.inicioColuna;
    if (!_bloqueado[_pincelLinha][_pincelColuna]) {
      _pintado[_pincelLinha][_pincelColuna] = true;
    }

    if (notificarPai) {
      _emitirProgresso();
    }
  }

  void _emitirProgresso() {
    if (widget.aoAtualizarProgresso == null) return;
    int totalPintaveis = 0;
    int totalPintadas = 0;
    for (int r = 0; r < widget.linhas; r++) {
      for (int c = 0; c < widget.colunas; c++) {
        if (!_bloqueado[r][c]) {
          totalPintaveis++;
          if (_pintado[r][c]) totalPintadas++;
        }
      }
    }
    final pct = totalPintaveis == 0 ? 1.0 : (totalPintadas / totalPintaveis);
    widget.aoAtualizarProgresso!(pct);
  }

  void _moverEmLinhaReta(int dr, int dc) {
    int r = _pincelLinha;
    int c = _pincelColuna;
    bool moveu = false;

    while (true) {
      final nr = r + dr;
      final nc = c + dc;
      if (nr < 0 || nc < 0 || nr >= widget.linhas || nc >= widget.colunas) break;
      if (_bloqueado[nr][nc]) break;
      r = nr;
      c = nc;
      _pintado[r][c] = true;
      moveu = true;
    }

    if (moveu) {
      setState(() {
        _pincelLinha = r;
        _pincelColuna = c;
      });
      _emitirProgresso();
    }
  }

  void _processarSwipe(Offset fimToque) {
    if (_inicioToque == null) return;
    final dx = fimToque.dx - _inicioToque!.dx;
    final dy = fimToque.dy - _inicioToque!.dy;
    _inicioToque = null;

    const limiteMinimo = 20.0;
    if (dx.abs() < limiteMinimo && dy.abs() < limiteMinimo) return;

    if (dx.abs() > dy.abs()) {
      _moverEmLinhaReta(0, dx > 0 ? 1 : -1);
    } else {
      _moverEmLinhaReta(dy > 0 ? 1 : -1, 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) => _inicioToque = details.localPosition,
      onPanEnd: (details) {
        if (_inicioToque != null) {
          _processarSwipe(_inicioToque! + details.velocity.pixelsPerSecond * 0.05);
        }
      },
      onPanUpdate: (details) {
        if (_inicioToque != null) {
          final delta = details.localPosition - _inicioToque!;
          if (delta.distance >= 24) {
            _processarSwipe(details.localPosition);
          }
        }
      },
      child: AspectRatio(
        aspectRatio: widget.colunas / widget.linhas,
        child: CustomPaint(
          painter: _ParedePainter(
            linhas: widget.linhas,
            colunas: widget.colunas,
            bloqueado: _bloqueado,
            pintado: _pintado,
            pincelLinha: _pincelLinha,
            pincelColuna: _pincelColuna,
            corTinta: widget.corTinta,
            obstaculos: widget.obstaculos,
          ),
        ),
      ),
    );
  }
}

class _ParedePainter extends CustomPainter {
  final int linhas;
  final int colunas;
  final List<List<bool>> bloqueado;
  final List<List<bool>> pintado;
  final int pincelLinha;
  final int pincelColuna;
  final Color corTinta;
  final List<ObstaculoFase11a20> obstaculos;

  const _ParedePainter({
    required this.linhas,
    required this.colunas,
    required this.bloqueado,
    required this.pintado,
    required this.pincelLinha,
    required this.pincelColuna,
    required this.corTinta,
    required this.obstaculos,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / colunas;
    final cellH = size.height / linhas;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFF5F5F5),
    );

    final paintTinta = Paint()..color = corTinta;
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (!bloqueado[r][c] && pintado[r][c]) {
          canvas.drawRect(
            Rect.fromLTWH(c * cellW, r * cellH, cellW + 0.5, cellH + 0.5),
            paintTinta,
          );
        }
      }
    }

    for (final obs in obstaculos) {
      final rect = Rect.fromLTWH(
        obs.coluna * cellW,
        obs.linha * cellH,
        obs.largura * cellW,
        obs.altura * cellH,
      );

      switch (obs.tipo) {
        case TipoObstaculo11a20.porta:
          canvas.drawRect(rect, Paint()..color = const Color(0xFF6D4C41));
          break;
        case TipoObstaculo11a20.janela:
          canvas.drawRect(rect, Paint()..color = const Color(0xFF90CAF9));
          canvas.drawRect(
            rect,
            Paint()
              ..color = const Color(0xFF37474F)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
          break;
        case TipoObstaculo11a20.ralo:
          canvas.drawRect(rect, Paint()..color = const Color(0xFF546E7A));
          break;
      }
    }

    final pincelRect = Rect.fromLTWH(
      pincelColuna * cellW + 2,
      pincelLinha * cellH + 2,
      (cellW - 4).clamp(4, cellW),
      (cellH - 4).clamp(4, cellH),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(pincelRect, const Radius.circular(4)),
      Paint()..color = const Color(0xFF212121),
    );
  }

  @override
  bool shouldRepaint(covariant _ParedePainter oldDelegate) => true;
}