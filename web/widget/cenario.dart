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
        painter: _FundoCapituloPainter(capitulo: capitulo, corElemento: tema.elementoFundo),
        child: child,
      ),
    );
  }
}

class _FundoCapituloPainter extends CustomPainter {
  final int capitulo;
  final Color corElemento;

  const _FundoCapituloPainter({required this.capitulo, required this.corElemento});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = corElemento.withOpacity(0.55);

    if (capitulo == 1) {
      // Bairro de manhã: copas de árvores suaves nas laterais
      canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.42), 42, paint);
      canvas.drawCircle(Offset(size.width * 0.92, size.height * 0.48), 48, paint);
    } else if (capitulo == 2) {
      // Cidade de manhã: silhueta de prédios ao fundo
      canvas.drawRect(Rect.fromLTWH(size.width * 0.04, size.height * 0.25, 55, 160), paint);
      canvas.drawRect(Rect.fromLTWH(size.width * 0.80, size.height * 0.20, 62, 180), paint);
    } else {
      // Cidade à noite: prédios escuros com janelinhas acesas
      canvas.drawRect(Rect.fromLTWH(size.width * 0.04, size.height * 0.24, 58, 175), paint);
      canvas.drawRect(Rect.fromLTWH(size.width * 0.80, size.height * 0.18, 64, 195), paint);

      final luz = Paint()..color = const Color(0xFFFFF176).withOpacity(0.8);
      for (int r = 0; r < 4; r++) {
        canvas.drawRect(Rect.fromLTWH(size.width * 0.07, size.height * 0.28 + r * 28, 10, 12), luz);
        canvas.drawRect(Rect.fromLTWH(size.width * 0.83, size.height * 0.23 + r * 30, 12, 14), luz);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FundoCapituloPainter oldDelegate) {
    return oldDelegate.capitulo != capitulo || oldDelegate.corElemento != corElemento;
  }
}