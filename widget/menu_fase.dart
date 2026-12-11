import 'package:flutter/material.dart';
import '../services/bonus_regras.dart';
import '../services/regras_lojas.dart';

Widget _estrelas(int n, {double tam = 48, double gap = 6}) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (i) => Padding(
          padding: EdgeInsets.symmetric(horizontal: gap),
          child: Icon(
            Icons.star_rounded,
            size: tam > 30 && i == 1 ? tam * 1.25 : tam,
            color: i < n ? const Color(0xFFFBBF24) : const Color(0xFFE5E7EB),
          ),
        ),
      ),
    );

class _MoedaPainter extends CustomPainter {
  final double tam;
  const _MoedaPainter({this.tam = 18});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = (size.width < size.height ? size.width : size.height) / 2 - 1;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = const Color(0xFFFEF08A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(
      c,
      r * 0.65,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
  }

  @override
  bool shouldRepaint(covariant _MoedaPainter old) => old.tam != tam;
}

Widget _moedaBadge(int valor, {String prefixo = ''}) => DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          CustomPaint(size: const Size(20, 20), painter: const _MoedaPainter(tam: 20)),
          const SizedBox(width: 6),
          Text(
            '$prefixo$valor',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF3F2E26)),
          ),
        ]),
      ),
    );

class _JanelaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(full, const Radius.circular(4)),
      Paint()..color = const Color(0xFF2B3554),
    );
    final vidro = full.deflate(size.width * 0.15);
    canvas.drawRect(vidro, Paint()..color = const Color(0xFF9EC5F8));
    canvas.drawPath(
      Path()
        ..moveTo(vidro.left + vidro.width * 0.2, vidro.bottom)
        ..lineTo(vidro.left + vidro.width * 0.55, vidro.bottom)
        ..lineTo(vidro.right - vidro.width * 0.15, vidro.top)
        ..lineTo(vidro.left + vidro.width * 0.45, vidro.top)
        ..close(),
      Paint()..color = const Color(0x88FFFFFF),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _ArPainter extends CustomPainter {
  final DirecaoSeta seta;
  final Color cor;
  const _ArPainter({required this.seta, required this.cor});

  @override
  void paint(Canvas canvas, Size size) {
    final corpo = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, size.height * 0.2, size.width - 4, size.height * 0.6),
      const Radius.circular(6),
    );
    canvas.drawRRect(corpo, Paint()..color = Colors.white);
    canvas.drawRRect(
      corpo,
      Paint()
        ..color = cor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.5),
      size.height * 0.2,
      Paint()..color = const Color(0xFF334155),
    );
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.5),
      size.height * 0.07,
      Paint()..color = const Color(0xFFCBD5E1),
    );
    final p = Paint()
      ..color = const Color(0xFF0369A1)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final cx = size.width * 0.30, cy = size.height * 0.5, len = size.width * 0.14;
    final dx = seta.dc * len, dy = seta.dr * len, ex = cx + dx, ey = cy + dy;
    canvas.drawLine(Offset(cx - dx, cy - dy), Offset(ex, ey), p);
    canvas.drawLine(Offset(ex, ey), Offset(ex - dx * 0.45 - dy * 0.45, ey - dy * 0.45 + dx * 0.45), p);
    canvas.drawLine(Offset(ex, ey), Offset(ex - dx * 0.45 + dy * 0.45, ey - dy * 0.45 - dx * 0.45), p);
  }

  @override
  bool shouldRepaint(covariant _ArPainter old) => old.seta != seta || old.cor != cor;
}

class MenuFase extends StatelessWidget {
  final int moedas, qtdAr, qtdJanela2x, indiceSeta;
  final bool horizontal;
  final FerramentaBonus ferramenta;
  final VoidCallback onAlternarOrientacao,
      onAlternarSeta,
      onSelecionarAr,
      onSelecionarJanela2x,
      onAbrirFases,
      onAbrirLoja;

  const MenuFase({
    super.key,
    required this.moedas,
    required this.qtdAr,
    required this.qtdJanela2x,
    required this.horizontal,
    required this.indiceSeta,
    required this.ferramenta,
    required this.onAlternarOrientacao,
    required this.onAlternarSeta,
    required this.onSelecionarAr,
    required this.onSelecionarJanela2x,
    required this.onAbrirFases,
    required this.onAbrirLoja,
  });

  @override
  Widget build(BuildContext context) {
    final seta = direcoesSeta[indiceSeta % direcoesSeta.length];
    final icAr = CustomPaint(
      size: const Size(34, 28),
      painter: _ArPainter(
        seta: seta,
        cor: ferramenta == FerramentaBonus.ar ? const Color(0xFF0369A1) : const Color(0xFF3F2E26),
      ),
    );
    final icJan = CustomPaint(size: const Size(28, 28), painter: _JanelaPainter());

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFFFAF6F0),
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            height: 36,
            child: Center(
              child: ferramenta != FerramentaBonus.nenhuma
                  ? const Text(
                      'Selecionar o lugar na parede arrastando com o touch, até ficar verde',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xFF4A2E2B), fontSize: 12, fontWeight: FontWeight.w700),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 4),
          Row(children: [
            _btn(
              'Ar',
              ferramenta == FerramentaBonus.ar,
              onSelecionarAr,
              custom: icAr,
              quantidade: qtdAr,
            ),
            _btn(
              'Janela',
              ferramenta == FerramentaBonus.janela2x,
              onSelecionarJanela2x,
              custom: icJan,
              quantidade: qtdJanela2x,
            ),
            _btn('Fases', false, onAbrirFases, icone: Icons.grid_view_rounded),
            _btn(
              '${LojaRegras.tituloLoja} ($moedas)',
              false,
              onAbrirLoja,
              icone: Icons.storefront_rounded,
              destaque: true,
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _btn(
    String rot,
    bool ativo,
    VoidCallback onTap, {
    IconData? icone,
    Widget? custom,
    bool destaque = false,
    int? quantidade,
  }) {
    final fundo = destaque
        ? const Color(0xFFF59E0B)
        : ativo
            ? const Color(0xFFE0F2FE)
            : Colors.white;
    final borda = destaque
        ? const Color(0xFFB45309)
        : ativo
            ? const Color(0xFF0369A1)
            : const Color(0xFFE5E7EB);
    final sombra = destaque
        ? const Color(0xFFB45309)
        : ativo
            ? const Color(0xFF0369A1)
            : const Color(0xFFD1D5DB);
    final cor = destaque
        ? Colors.white
        : ativo
            ? const Color(0xFF0369A1)
            : const Color(0xFF3F2E26);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fundo,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borda, width: 1.5),
            boxShadow: [BoxShadow(color: sombra, offset: const Offset(0, 3))],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(height: 30, child: Center(child: custom ?? Icon(icone, color: cor, size: 26))),
                const SizedBox(height: 4),
                quantidade != null
                    ? Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '$rot ',
                              style: TextStyle(color: cor, fontSize: 11, fontWeight: FontWeight.w800),
                            ),
                            TextSpan(
                              text: '+$quantidade',
                              style: const TextStyle(
                                color: Color(0xFF15803D),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : Text(
                        rot,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: cor, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}


class TelaConclusaoFase extends StatelessWidget {
  final int faseConcluida, estrelas, moedasGanhas, moedasTotais;
  final VoidCallback onProximaFase, onRepetir, onVoltarInicio;

  const TelaConclusaoFase({
    super.key,
    required this.faseConcluida,
    required this.estrelas,
    required this.moedasGanhas,
    required this.moedasTotais,
    required this.onProximaFase,
    required this.onRepetir,
    required this.onVoltarInicio,
  });

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0xFFFAF6F0).withValues(alpha: 0.96),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(children: [
              Align(alignment: Alignment.centerRight, child: _moedaBadge(moedasTotais)),
              const Spacer(),
              _estrelas(estrelas),
              const SizedBox(height: 12),
              Text('FASE $faseConcluida',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Color(0xFF78685E))),
              const SizedBox(height: 14),
              DecoratedBox(
                decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [BoxShadow(color: Color(0xFFB91C1C), offset: Offset(0, 5))]),
                child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Icon(Icons.sentiment_satisfied_alt, color: Colors.white, size: 36)),
              ),
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [BoxShadow(color: Color(0xFFB45309), offset: Offset(0, 4))]),
                child: const SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Concluída!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _moedaBadge(moedasGanhas, prefixo: '+'),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: onProximaFase,
                  child: const Text('Próxima fase', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                _btn(Icons.refresh, onRepetir),
                const SizedBox(width: 12),
                _btn(Icons.home, onVoltarInicio),
              ]),
              const Spacer(),
            ]),
          ),
        ),
      );

  Widget _btn(IconData icone, VoidCallback onTap) => Expanded(
        child: SizedBox(
          height: 50,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF4B5563),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            onPressed: onTap,
            child: Icon(icone, size: 26),
          ),
        ),
      );
}

class TelaSelecaoFases extends StatelessWidget {
  final int totalFases, faseAtual, maiorFaseLiberada;
  final Map<int, int> estrelasPorFase;
  final ValueChanged<int> onSelecionarFase;
  final VoidCallback onFechar;

  const TelaSelecaoFases({
    super.key,
    this.totalFases = 28,
    required this.faseAtual,
    required this.maiorFaseLiberada,
    required this.estrelasPorFase,
    required this.onSelecionarFase,
    required this.onFechar,
  });

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0xFFFAF6F0).withValues(alpha: 0.98),
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(alignment: Alignment.center, children: [
                const Text('Fases',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF4A2E2B))),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: onFechar,
                    borderRadius: BorderRadius.circular(24),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: SizedBox(width: 42, height: 42, child: Icon(Icons.close, color: Color(0xFF4B5563))),
                    ),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.92),
                itemCount: totalFases,
                itemBuilder: (ctx, idx) {
                  final n = idx + 1,
                      livre = n <= maiorFaseLiberada,
                      est = estrelasPorFase[n] ?? 0,
                      atual = n == faseAtual;
                  final fundo = !livre
                      ? const Color(0xFFE5E7EB)
                      : atual
                          ? const Color(0xFFEF4444)
                          : est > 0
                              ? Colors.white
                              : const Color(0xFFF3EFEA);
                  final texto = !livre
                      ? const Color(0xFF9CA3AF)
                      : atual
                          ? Colors.white
                          : est > 0
                              ? const Color(0xFF3F2E26)
                              : const Color(0xFF8C7A70);
                  return InkWell(
                    onTap: livre ? () => onSelecionarFase(n) : null,
                    borderRadius: BorderRadius.circular(16),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fundo,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: atual ? const Color(0xFFB91C1C) : const Color(0x1A000000),
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('$n', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: texto)),
                        const SizedBox(height: 4),
                        if (!livre)
                          const Icon(Icons.lock_rounded, size: 17, color: Color(0xFF9CA3AF))
                        else if (est > 0)
                          _estrelas(est, tam: 15, gap: 1)
                        else
                          const SizedBox(height: 17),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ]),
        ),
      );
}
