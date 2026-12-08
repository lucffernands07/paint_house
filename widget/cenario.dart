import 'package:flutter/material.dart';

class CenarioTema {
  final Color ceuTopo;
  final Color ceuBase;
  final Color elementoFundo;
  final Color corTintaPadrao;

  const CenarioTema({
    required this.ceuTopo,
    required this.ceuBase,
    required this.elementoFundo,
    required this.corTintaPadrao,
  });

  static CenarioTema porCapitulo(int capitulo) {
    switch (capitulo) {
      case 2:
        return const CenarioTema(
          ceuTopo: Color(0xFF7EC8E3),
          ceuBase: Color(0xFFFDF3C6),
          elementoFundo: Color(0xFF90A4AE),
          corTintaPadrao: Color(0xFFE65100),
        );
      case 3:
        return const CenarioTema(
          ceuTopo: Color(0xFF0D1B2A),
          ceuBase: Color(0xFF1B263B),
          elementoFundo: Color(0xFF27374D),
          corTintaPadrao: Color(0xFF00E5FF),
        );
      case 1:
      default:
        return const CenarioTema(
          ceuTopo: Color(0xFFFFD54F),
          ceuBase: Color(0xFFFFB300),
          elementoFundo: Color(0xFF66BB6A),
          corTintaPadrao: Color(0xFF1E88E5),
        );
    }
  }
}

class CenarioWidget extends StatelessWidget {
  final int capitulo;
  final Widget child;

  const CenarioWidget({
    super.key,
    required this.capitulo,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final tema = CenarioTema.porCapitulo(capitulo);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tema.ceuTopo, tema.ceuBase],
        ),
      ),
      child: CustomPaint(
        painter: _FundoCapituloPainter(
          capitulo: capitulo,
          corElemento: tema.elementoFundo,
        ),
        child: child,
      ),
    );
  }
}

class _FundoCapituloPainter extends CustomPainter {
  final int capitulo;
  final Color corElemento;

  const _FundoCapituloPainter({
    required this.capitulo,
    required this.corElemento,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final calcadaTop = h * 0.72;
    final calcadaAltura = h * 0.08;
    final ruaTop = calcadaTop + calcadaAltura;
    final ruaAltura = h - ruaTop;

    // 1. Cenário ao fundo por capítulo
    if (capitulo == 1) {
      // Bairro de manhã: árvores com tronco e arbustos nas laterais
      _desenharArvore(
        canvas,
        pe: Offset(w * 0.10, calcadaTop),
        raioCopa: 34,
        corCopa: const Color(0xFF55A630),
        corDetalhe: const Color(0xFF80B918),
      );
      _desenharArbusto(
        canvas,
        pe: Offset(w * 0.18, calcadaTop),
        largura: 44,
        altura: 20,
        cor: const Color(0xFF6A994E),
      );
      _desenharArvore(
        canvas,
        pe: Offset(w * 0.90, calcadaTop),
        raioCopa: 38,
        corCopa: const Color(0xFF55A630),
        corDetalhe: const Color(0xFF80B918),
      );
      _desenharArbusto(
        canvas,
        pe: Offset(w * 0.82, calcadaTop),
        largura: 40,
        altura: 18,
        cor: const Color(0xFF6A994E),
      );
    } else if (capitulo == 2) {
      // Cidade de manhã: prédios ao fundo apoiados na calçada
      final predioPaint = Paint()..color = corElemento.withValues(alpha: 0.55);
      canvas.drawRect(
        Rect.fromLTWH(w * 0.04, calcadaTop - 150, 56, 150),
        predioPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(w * 0.82, calcadaTop - 175, 62, 175),
        predioPaint,
      );
    } else {
      // Cidade à noite: prédios escuros com janelas acesas
      final predioNoite = Paint()..color = corElemento.withValues(alpha: 0.7);
      canvas.drawRect(
        Rect.fromLTWH(w * 0.04, calcadaTop - 160, 58, 160),
        predioNoite,
      );
      canvas.drawRect(
        Rect.fromLTWH(w * 0.82, calcadaTop - 185, 62, 185),
        predioNoite,
      );

      final luz = Paint()..color = const Color(0xFFFFF176).withValues(alpha: 0.85);
      for (int r = 0; r < 4; r++) {
        canvas.drawRect(
          Rect.fromLTWH(w * 0.07, calcadaTop - 140 + r * 30, 10, 12),
          luz,
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.85, calcadaTop - 160 + r * 32, 12, 14),
          luz,
        );
      }
    }

    // 2. Calçada onde a casa fica apoiada
    final isNoite = capitulo == 3;
    canvas.drawRect(
      Rect.fromLTWH(0, calcadaTop, w, calcadaAltura),
      Paint()..color = isNoite ? const Color(0xFF334155) : const Color(0xFFE5E7EB),
    );
    // Faixa superior (meio-fio) da calçada
    canvas.drawRect(
      Rect.fromLTWH(0, calcadaTop, w, 6),
      Paint()..color = isNoite ? const Color(0xFF475569) : const Color(0xFFF9FAFB),
    );
    // Linha inferior de borda com a rua
    canvas.drawRect(
      Rect.fromLTWH(0, ruaTop - 4, w, 4),
      Paint()..color = isNoite ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1),
    );

    // 3. Rua na parte inferior
    canvas.drawRect(
      Rect.fromLTWH(0, ruaTop, w, ruaAltura),
      Paint()..color = isNoite ? const Color(0xFF111827) : const Color(0xFF4B5563),
    );

    // Faixas tracejadas da rua
    final faixaPaint = Paint()
      ..color = isNoite ? const Color(0xFFFACC15).withValues(alpha: 0.75) : const Color(0xFFFDE047);
    final faixaY = ruaTop + ruaAltura * 0.42;
    const faixaLargura = 28.0;
    const espaco = 22.0;
    for (double x = 14; x < w - 10; x += faixaLargura + espaco) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, faixaY, faixaLargura, 5),
          const Radius.circular(2.5),
        ),
        faixaPaint,
      );
    }
  }

  void _desenharArvore(
    Canvas canvas, {
    required Offset pe,
    required double raioCopa,
    required Color corCopa,
    required Color corDetalhe,
  }) {
    // Tronco
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(pe.dx - 5, pe.dy - raioCopa * 1.1, 10, raioCopa * 1.1),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF8D5524),
    );

    // Copa principal
    final centroCopa = Offset(pe.dx, pe.dy - raioCopa * 1.35);
    canvas.drawCircle(centroCopa, raioCopa, Paint()..color = corCopa);

    // Camada interna mais clara para dar volume
    canvas.drawCircle(
      Offset(centroCopa.dx - raioCopa * 0.18, centroCopa.dy - raioCopa * 0.15),
      raioCopa * 0.72,
      Paint()..color = corDetalhe.withValues(alpha: 0.65),
    );
  }

  void _desenharArbusto(
    Canvas canvas, {
    required Offset pe,
    required double largura,
    required double altura,
    required Color cor,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(pe.dx - largura * 0.5, pe.dy - altura, largura, altura),
        Radius.circular(altura * 0.5),
      ),
      Paint()..color = cor,
    );
  }

  @override
  bool shouldRepaint(covariant _FundoCapituloPainter oldDelegate) {
    return oldDelegate.capitulo != capitulo || oldDelegate.corElemento != corElemento;
  }
}
