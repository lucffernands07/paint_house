import 'package:flutter/material.dart';

class Parede extends StatelessWidget {
  final int linhas;
  final int colunas;
  final List<List<int>> grade;
  final List<List<bool>> pintado;
  final int pincelLinha;
  final int pincelColuna;
  final Color corTinta;
  final int capitulo;
  final double tamanhoCelula;

  const Parede({
    super.key,
    this.linhas = 7,
    this.colunas = 6,
    required this.grade,
    required this.pintado,
    required this.pincelLinha,
    required this.pincelColuna,
    this.corTinta = const Color(0xFF0099FF),
    this.capitulo = 1,
    required this.tamanhoCelula,
  });

  @override
  Widget build(BuildContext context) {
    final larguraGrade = colunas * tamanhoCelula;
    final alturaGrade = linhas * tamanhoCelula;
    final alturaTelhado = tamanhoCelula * 0.72;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: larguraGrade + 28,
          height: alturaTelhado + 16,
          child: CustomPaint(
            painter: _TelhadoPainter(
              larguraCorpo: larguraGrade,
              alturaTelhado: alturaTelhado,
              isNoite: capitulo == 3,
            ),
          ),
        ),
        Container(
          width: larguraGrade,
          height: alturaGrade,
          decoration: BoxDecoration(
            color: capitulo == 3 ? const Color(0xFF232C42) : const Color(0xFFF7F7F7),
            border: Border.all(color: const Color(0xFFD8DCE2), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 10,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _ParedePainter(
              linhas: linhas,
              colunas: colunas,
              grade: grade,
              pintado: pintado,
              pincelLinha: pincelLinha,
              pincelColuna: pincelColuna,
              corTinta: corTinta,
              tamanhoCelula: tamanhoCelula,
            ),
          ),
        ),
        Container(
          width: larguraGrade + 16,
          height: 10,
          decoration: BoxDecoration(
            color: const Color(0xFFDCE1E7),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }
}

class _TelhadoPainter extends CustomPainter {
  final double larguraCorpo;
  final double alturaTelhado;
  final bool isNoite;

  _TelhadoPainter({
    required this.larguraCorpo,
    required this.alturaTelhado,
    required this.isNoite,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centroX = size.width / 2;
    final baseY = size.height - 2;
    final topoY = baseY - alturaTelhado;

    // Chaminé cinza no topo esquerdo
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centroX - larguraCorpo * 0.34, topoY - 12, 18, 16),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFA8B0BA),
    );

    // Sombra inferior do telhado
    final sombraPath = Path()
      ..moveTo(centroX - larguraCorpo * 0.5 - 12, baseY - 10)
      ..lineTo(centroX + larguraCorpo * 0.5 + 12, baseY - 10)
      ..lineTo(centroX + larguraCorpo * 0.5 + 2, baseY)
      ..lineTo(centroX - larguraCorpo * 0.5 - 2, baseY)
      ..close();
    canvas.drawPath(sombraPath, Paint()..color = const Color(0xFF1A2038));

    // Faixa principal do telhado
    final telhadoColor = isNoite ? const Color(0xFF1B243B) : const Color(0xFF2B3554);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centroX - larguraCorpo * 0.5 - 14,
          topoY,
          larguraCorpo + 28,
          alturaTelhado - 8,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = telhadoColor,
    );
  }

  @override
  bool shouldRepaint(covariant _TelhadoPainter oldDelegate) =>
      oldDelegate.larguraCorpo != larguraCorpo ||
      oldDelegate.alturaTelhado != alturaTelhado ||
      oldDelegate.isNoite != isNoite;
}

class _ParedePainter extends CustomPainter {
  final int linhas;
  final int colunas;
  final List<List<int>> grade;
  final List<List<bool>> pintado;
  final int pincelLinha;
  final int pincelColuna;
  final Color corTinta;
  final double tamanhoCelula;

  _ParedePainter({
    required this.linhas,
    required this.colunas,
    required this.grade,
    required this.pintado,
    required this.pincelLinha,
    required this.pincelColuna,
    required this.corTinta,
    required this.tamanhoCelula,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tintaPaint = Paint()..color = corTinta;
    final respingoPaint = Paint()..color = corTinta.withValues(alpha: 0.75);

    // 1. Células pintadas + respingos decorativos
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (r < pintado.length && c < pintado[r].length && pintado[r][c]) {
          final rect = Rect.fromLTWH(
            c * tamanhoCelula,
            r * tamanhoCelula,
            tamanhoCelula + 0.6,
            tamanhoCelula + 0.6,
          );
          canvas.drawRect(rect, tintaPaint);

          if ((r + c) % 2 == 0) {
            canvas.drawCircle(
              Offset(rect.left + tamanhoCelula * 0.25, rect.top + tamanhoCelula * 0.25),
              tamanhoCelula * 0.055,
              respingoPaint,
            );
          }
          if ((r * 3 + c) % 3 == 0) {
            canvas.drawCircle(
              Offset(rect.right - tamanhoCelula * 0.22, rect.bottom - tamanhoCelula * 0.24),
              tamanhoCelula * 0.045,
              respingoPaint,
            );
          }
        }
      }
    }

    // 2. Obstáculos da grade: 1 = parede sólida/madeira, 2 = janela, 3 = jardineira, 4 = ralo
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        final tipo = (r < grade.length && c < grade[r].length) ? grade[r][c] : 0;
        final rect = Rect.fromLTWH(
          c * tamanhoCelula,
          r * tamanhoCelula,
          tamanhoCelula,
          tamanhoCelula,
        );

        if (tipo == 1) {
          _desenharMadeira(canvas, rect);
        } else if (tipo == 2) {
          _desenharJanela(canvas, rect);
        } else if (tipo == 3) {
          _desenharJardineira(canvas, rect);
        } else if (tipo == 4) {
          _desenharRalo(canvas, rect);
        }
      }
    }

    // 3. Pincel / esponja na posição atual
    if (pincelLinha >= 0 &&
        pincelLinha < linhas &&
        pincelColuna >= 0 &&
        pincelColuna < colunas) {
      _desenharPincel(
        canvas,
        Rect.fromLTWH(
          pincelColuna * tamanhoCelula,
          pincelLinha * tamanhoCelula,
          tamanhoCelula,
          tamanhoCelula,
        ),
      );
    }
  }

  void _desenharMadeira(Canvas canvas, Rect rect) {
    canvas.drawRect(rect, Paint()..color = const Color(0xFFC47A3E));
    final ripaEscura = Paint()..color = const Color(0xFF9E5A25);
    final brilho = Paint()..color = const Color(0xFFD99052);
    final alturaRipa = rect.height / 3;

    for (int i = 0; i < 3; i++) {
      final y = rect.top + i * alturaRipa;
      canvas.drawRect(
        Rect.fromLTWH(rect.left + 2, y + 1, rect.width - 4, 2),
        brilho,
      );
      canvas.drawRect(
        Rect.fromLTWH(rect.left, y + alturaRipa - 1.5, rect.width, 1.5),
        ripaEscura,
      );
    }
  }

  void _desenharJanela(Canvas canvas, Rect rect) {
    final moldura = rect.deflate(rect.width * 0.12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(moldura, const Radius.circular(3)),
      Paint()..color = const Color(0xFF2B3554),
    );
    final vidro = moldura.deflate(rect.width * 0.10);
    canvas.drawRect(vidro, Paint()..color = const Color(0xFF9EC5F8));

    final reflexo = Path()
      ..moveTo(vidro.left + vidro.width * 0.2, vidro.bottom)
      ..lineTo(vidro.left + vidro.width * 0.55, vidro.bottom)
      ..lineTo(vidro.right - vidro.width * 0.15, vidro.top)
      ..lineTo(vidro.left + vidro.width * 0.45, vidro.top)
      ..close();
    canvas.drawPath(reflexo, Paint()..color = const Color(0x66FFFFFF));
  }

  void _desenharJardineira(Canvas canvas, Rect rect) {
    _desenharMadeira(canvas, rect);
    final gramaAltura = rect.height * 0.28;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(rect.left - 1, rect.top - 1, rect.width + 2, gramaAltura),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF4CAF2E),
    );
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.top + gramaAltura - 2, rect.width, 2),
      Paint()..color = const Color(0xFF2E7D1B),
    );
  }

  void _desenharRalo(Canvas canvas, Rect rect) {
    final base = rect.deflate(rect.width * 0.15);
    canvas.drawRRect(
      RRect.fromRectAndRadius(base, const Radius.circular(3)),
      Paint()..color = const Color(0xFF8C95A0),
    );
    final frestaPaint = Paint()..color = const Color(0xFF2F3640);
    final espaco = base.height / 5;
    for (int i = 1; i <= 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(base.left + 4, base.top + i * espaco - 1.5, base.width - 8, 3),
        frestaPaint,
      );
    }
  }

  void _desenharPincel(Canvas canvas, Rect rect) {
    final pad = rect.width * 0.14;
    final corpo = rect.deflate(pad);
    canvas.drawRRect(
      RRect.fromRectAndRadius(corpo, const Radius.circular(8)),
      Paint()..color = corTinta.withValues(alpha: 0.92),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(corpo.deflate(2), const Radius.circular(6)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _ParedePainter oldDelegate) => true;
}
