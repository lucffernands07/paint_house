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
    final mostrarPincel = pincelLinha >= 0 &&
        pincelLinha < linhas &&
        pincelColuna >= 0 &&
        pincelColuna < colunas;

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
          child: Stack(
            children: [
              CustomPaint(
                size: Size(larguraGrade, alturaGrade),
                painter: _ParedePainter(
                  linhas: linhas,
                  colunas: colunas,
                  grade: grade,
                  pintado: pintado,
                  corTinta: corTinta,
                  tamanhoCelula: tamanhoCelula,
                ),
              ),
              if (mostrarPincel)
                Positioned(
                  left: pincelColuna * tamanhoCelula - tamanhoCelula * 0.12,
                  top: pincelLinha * tamanhoCelula - tamanhoCelula * 0.12,
                  width: tamanhoCelula * 1.24,
                  height: tamanhoCelula * 1.24,
                  child: IgnorePointer(
                    child: Image.network(
                      'icons/pincel-512.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => CustomPaint(
                        painter: _PincelFallbackPainter(corTinta: corTinta),
                      ),
                    ),
                  ),
                ),
            ],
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

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centroX - larguraCorpo * 0.34, topoY - 12, 18, 16),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFA8B0BA),
    );

    final sombraPath = Path()
      ..moveTo(centroX - larguraCorpo * 0.5 - 12, baseY - 10)
      ..lineTo(centroX + larguraCorpo * 0.5 + 12, baseY - 10)
      ..lineTo(centroX + larguraCorpo * 0.5 + 2, baseY)
      ..lineTo(centroX - larguraCorpo * 0.5 - 2, baseY)
      ..close();
    canvas.drawPath(sombraPath, Paint()..color = const Color(0xFF1A2038));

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
  final Color corTinta;
  final double tamanhoCelula;

  _ParedePainter({
    required this.linhas,
    required this.colunas,
    required this.grade,
    required this.pintado,
    required this.corTinta,
    required this.tamanhoCelula,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tintaPaint = Paint()..color = corTinta;
    final respingoPaint = Paint()..color = corTinta.withValues(alpha: 0.75);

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

    final visitadoBloco = List.generate(linhas, (_) => List.filled(colunas, false));

    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (visitadoBloco[r][c]) continue;
        final tipo = (r < grade.length && c < grade[r].length) ? grade[r][c] : 0;
        final rect = Rect.fromLTWH(
          c * tamanhoCelula,
          r * tamanhoCelula,
          tamanhoCelula,
          tamanhoCelula,
        );

        if (tipo == 1) {
          visitadoBloco[r][c] = true;
          _desenharMadeira(canvas, rect);
        } else if (tipo == 2) {
          visitadoBloco[r][c] =
            
