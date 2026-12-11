import 'dart:math';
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
  final double velocidadePincel;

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
    this.velocidadePincel = 1.0,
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
    final vel = velocidadePincel.clamp(0.5, 2.0);
    final duracao = Duration(milliseconds: (180 / vel).round());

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
                AnimatedPositioned(
                  duration: duracao,
                  curve: Curves.easeOutCubic,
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

  static bool _ehArCondicionado(int tipo) => tipo == 5 || (tipo >= 50 && tipo <= 53);

  static double _anguloSeta(int tipo) {
    return switch (tipo) {
      51 => pi,
      52 => pi / 2,
      53 => -pi / 2,
      _ => 0,
    };
  }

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
          visitadoBloco[r][c] = true;
          _desenharJanela(canvas, rect);
        } else if (tipo == 3) {
          visitadoBloco[r][c] = true;
          _desenharJardineira(canvas, rect);
        } else if (tipo == 4) {
          visitadoBloco[r][c] = true;
          _desenharRalo(canvas, rect);
        } else if (_ehArCondicionado(tipo)) {
          if (c + 1 < colunas &&
              _ehArCondicionado(grade[r][c + 1]) &&
              !visitadoBloco[r][c + 1]) {
            visitadoBloco[r][c] = true;
            visitadoBloco[r][c + 1] = true;
            _desenharArCondicionado(
              canvas,
              Rect.fromLTWH(c * tamanhoCelula, r * tamanhoCelula, tamanhoCelula * 2, tamanhoCelula),
              anguloSeta: _anguloSeta(tipo),
            );
          } else if (r + 1 < linhas &&
              _ehArCondicionado(grade[r + 1][c]) &&
              !visitadoBloco[r + 1][c]) {
            visitadoBloco[r][c] = true;
            visitadoBloco[r + 1][c] = true;
            _desenharArCondicionado(
              canvas,
              Rect.fromLTWH(c * tamanhoCelula, r * tamanhoCelula, tamanhoCelula, tamanhoCelula * 2),
              anguloSeta: _anguloSeta(tipo),
            );
          } else {
            visitadoBloco[r][c] = true;
            _desenharArCondicionado(canvas, rect, anguloSeta: _anguloSeta(tipo));
          }
        } else if (tipo == 60 || tipo == 61) {
          final isCinza = tipo == 61;
          if (r + 1 < linhas && grade[r + 1][c] == tipo && !visitadoBloco[r + 1][c]) {
            visitadoBloco[r][c] = true;
            visitadoBloco[r + 1][c] = true;
            _desenharPorta(
              canvas,
              Rect.fromLTWH(c * tamanhoCelula, r * tamanhoCelula, tamanhoCelula, tamanhoCelula * 2),
              isCinza: isCinza,
            );
          } else {
            visitadoBloco[r][c] = true;
            _desenharPorta(canvas, rect, isCinza: isCinza);
          }
        } else if (tipo == 7) {
          if (c + 1 < colunas && grade[r][c + 1] == 7 && !visitadoBloco[r][c + 1]) {
            visitadoBloco[r][c] = true;
            visitadoBloco[r][c + 1] = true;
            _desenharJanelaDupla(
              canvas,
              Rect.fromLTWH(c * tamanhoCelula, r * tamanhoCelula, tamanhoCelula * 2, tamanhoCelula),
            );
          } else if (r + 1 < linhas && grade[r + 1][c] == 7 && !visitadoBloco[r + 1][c]) {
            visitadoBloco[r][c] = true;
            visitadoBloco[r + 1][c] = true;
            _desenharJanelaDupla(
              canvas,
              Rect.fromLTWH(c * tamanhoCelula, r * tamanhoCelula, tamanhoCelula, tamanhoCelula * 2),
            );
          } else {
            visitadoBloco[r][c] = true;
            _desenharJanelaDupla(canvas, rect);
          }
        }
      }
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
    canvas.drawRect(rect, Paint()..color = const Color(0xFF2B3554));
    final vidro = rect.deflate(rect.width * 0.14);
    canvas.drawRect(vidro, Paint()..color = const Color(0xFF9EC5F8));

    final reflexo = Path()
      ..moveTo(vidro.left + vidro.width * 0.2, vidro.bottom)
      ..lineTo(vidro.left + vidro.width * 0.55, vidro.bottom)
      ..lineTo(vidro.right - vidro.width * 0.15, vidro.top)
      ..lineTo(vidro.left + vidro.width * 0.45, vidro.top)
      ..close();
    canvas.drawPath(reflexo, Paint()..color = const Color(0x66FFFFFF));
  }

  void _desenharJanelaDupla(Canvas canvas, Rect rect) {
    canvas.drawRect(rect, Paint()..color = const Color(0xFF2B3554));
    final metadeW = rect.width / 2;
    for (int i = 0; i < 2; i++) {
      final painel = Rect.fromLTWH(
        rect.left + i * metadeW + rect.width * 0.04,
        rect.top + rect.height * 0.12,
        metadeW - rect.width * 0.08,
        rect.height * 0.76,
      );
      canvas.drawRect(painel, Paint()..color = const Color(0xFF9EC5F8));
    }
  }

  void _desenharArCondicionado(Canvas canvas, Rect rect, {required double anguloSeta}) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      Paint()..color = const Color(0xFFE5E7EB),
    );

    final areaSeta = Rect.fromLTWH(
      rect.left + rect.width * 0.06,
      rect.top + rect.height * 0.14,
      rect.width * 0.34,
      rect.height * 0.72,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(areaSeta, const Radius.circular(4)),
      Paint()..color = const Color(0xFFD1D5DB),
    );

    final raioSeta = min(areaSeta.width, areaSeta.height) * 0.34;
    canvas.save();
    canvas.translate(areaSeta.center.dx, areaSeta.center.dy);
    canvas.rotate(anguloSeta);
    final setaPaint = Paint()
      ..color = const Color(0xFF1E6F9F)
      ..strokeWidth = max(2.2, raioSeta * 0.28)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(-raioSeta * 0.75, 0),
      Offset(raioSeta * 0.65, 0),
      setaPaint,
    );
    final ponta = Path()
      ..moveTo(raioSeta * 0.15, -raioSeta * 0.55)
      ..lineTo(raioSeta * 0.75, 0)
      ..lineTo(raioSeta * 0.15, raioSeta * 0.55);
    canvas.drawPath(ponta, setaPaint);
    canvas.restore();

    final raio = min(rect.height * 0.38, rect.width * 0.24);
    final centro = Offset(rect.left + rect.width * 0.68, rect.center.dy);
    canvas.drawCircle(centro, raio, Paint()..color = const Color(0xFF4B5563));

    final paPaint = Paint()..color = const Color(0xFF1E6F9F);
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(centro.dx, centro.dy);
      canvas.rotate(i * (pi / 2));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(raio * 0.15, -raio * 0.22, raio * 0.72, raio * 0.44),
          const Radius.circular(4),
        ),
        paPaint,
      );
      canvas.restore();
    }
    canvas.drawCircle(centro, raio * 0.24, Paint()..color = const Color(0xFFE5E7EB));
  }

  void _desenharPorta(Canvas canvas, Rect rect, {required bool isCinza}) {
    final corpoCor = isCinza ? const Color(0xFF64748B) : const Color(0xFF8B4513);
    final detalheCor = isCinza ? const Color(0xFF475569) : const Color(0xFF5C2C0C);
    canvas.drawRect(rect, Paint()..color = corpoCor);
    canvas.drawRect(rect.deflate(rect.width * 0.16), Paint()..color = detalheCor);
    canvas.drawCircle(
      Offset(rect.right - rect.width * 0.24, rect.center.dy),
      max(2.5, rect.width * 0.07),
      Paint()..color = const Color(0xFFEAB308),
    );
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
    final cheio = Rect.fromLTWH(rect.left, rect.top, rect.width + 0.6, rect.height + 0.6);
    canvas.drawRect(cheio, Paint()..color = const Color(0xFF8C95A0));
    final frestaPaint = Paint()..color = const Color(0xFF2F3640);
    final espaco = rect.height / 5;
    for (int i = 1; i <= 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(rect.left + rect.width * 0.14, rect.top + i * espaco - 1.5, rect.width * 0.72, 3),
        frestaPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParedePainter oldDelegate) => true;
}

class _PincelFallbackPainter extends CustomPainter {
  final Color corTinta;

  const _PincelFallbackPainter({required this.corTinta});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.45);
    final s = size.width * 0.8;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-s * 0.09, -s * 0.46, s * 0.18, s * 0.42),
        Radius.circular(s * 0.06),
      ),
      Paint()..color = const Color(0xFF8D5524),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-s * 0.15, -s * 0.08, s * 0.30, s * 0.14),
        Radius.circular(s * 0.03),
      ),
      Paint()..color = const Color(0xFFCBD5E1),
    );
    final cerdasPath = Path()
      ..moveTo(-s * 0.17, s * 0.05)
      ..lineTo(s * 0.17, s * 0.05)
      ..quadraticBezierTo(s * 0.22, s * 0.36, 0, s * 0.44)
      ..quadraticBezierTo(-s * 0.22, s * 0.36, -s * 0.17, s * 0.05)
      ..close();
    canvas.drawPath(cerdasPath, Paint()..color = corTinta);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PincelFallbackPainter oldDelegate) =>
      oldDelegate.corTinta != corTinta;
}
