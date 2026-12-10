import 'package:flutter/material.dart';

enum FerramentaBonus { nenhuma, ar, janela2x }

class DirecaoSeta {
  final int dr, dc, codigo;
  final String rotulo;
  const DirecaoSeta({required this.dr, required this.dc, required this.codigo, required this.rotulo});
}

const List<DirecaoSeta> direcoesSeta = [
  DirecaoSeta(dr: 0, dc: -1, codigo: 51, rotulo: 'Esquerda'),
  DirecaoSeta(dr: 0, dc: 1, codigo: 50, rotulo: 'Direita'),
  DirecaoSeta(dr: -1, dc: 0, codigo: 53, rotulo: 'Cima'),
  DirecaoSeta(dr: 1, dc: 0, codigo: 52, rotulo: 'Baixo'),
];

Widget _estrelas(int n, {double tam = 48, double gap = 6}) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (i) => Padding(
          padding: EdgeInsets.symmetric(horizontal: gap),
          child: Icon(Icons.star_rounded,
              size: tam > 30 && i == 1 ? tam * 1.25 : tam,
              color: i < n ? const Color(0xFFFBBF24) : const Color(0xFFE5E7EB)),
        ),
      ),
    );

Widget _moedaBadge(int valor, {String prefixo = ''}) => DecoratedBox(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.monetization_on, color: Color(0xFFF59E0B), size: 20),
          const SizedBox(width: 6),
          Text('$prefixo$valor',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF3F2E26))),
        ]),
      ),
    );

class _JanelaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    canvas.drawRRect(
        RRect.fromRectAndRadius(full, const Radius.circular(4)), Paint()..color = const Color(0xFF2B3554));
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ArComSetaPainter extends CustomPainter {
  final DirecaoSeta seta;
  final Color cor;
  const _ArComSetaPainter({required this.seta, required this.cor});

  @override
  void paint(Canvas canvas, Size size) {
    final corpo = RRect.fromRectAndRadius(
        Rect.fromLTWH(2, size.height * 0.2, size.width - 4, size.height * 0.6), const Radius.circular(6));
    canvas.drawRRect(corpo, Paint()..color = Colors.white);
    canvas.drawRRect(
        corpo,
        Paint()
          ..color = cor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6);
    canvas.drawCircle(
        Offset(size.width * 0.72, size.height * 0.5), size.height * 0.2, Paint()..color = const Color(0xFF334155));
    canvas.drawCircle(
        Offset(size.width * 0.72, size.height * 0.5), size.height * 0.07, Paint()..color = const Color(0xFFCBD5E1));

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
  bool shouldRepaint(covariant _ArComSetaPainter old) => old.seta != seta || old.cor != cor;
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
  final void Function(FerramentaBonus bonus, Offset globalPos)? onArrastarAtualizar, onArrastarSoltar;
  final VoidCallback? onArrastarCancelar;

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
    this.onArrastarAtualizar,
    this.onArrastarSoltar,
    this.onArrastarCancelar,
  });

  @override
  Widget build(BuildContext context) {
    final seta = direcoesSeta[indiceSeta % direcoesSeta.length];
    final icAr = CustomPaint(
        size: const Size(38, 32),
        painter: _ArComSetaPainter(
            seta: seta, cor: ferramenta == FerramentaBonus.ar ? const Color(0xFF0369A1) : const Color(0xFF1F2937)));
    final icJan = CustomPaint(size: const Size(32, 32), painter: _JanelaPainter());

    return DecoratedBox(
      decoration: const BoxDecoration(
          color: Color(0xFFFBBF24), border: Border(top: BorderSide(color: Color(0xFFD97706), width: 2))),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (ferramenta != FerramentaBonus.nenhuma) ...[
                const Text('Arraste ou toque',
                    style: TextStyle(color: Color(0xFF1F2937), fontSize: 12, fontWeight: FontWeight.w700)),
                TextButton(
                  onPressed: onAlternarOrientacao,
                  child: Text(horizontal ? 'Horizontal' : 'Vertical',
                      style: const TextStyle(color: Color(0xFF1E3A8A), fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
              TextButton(
                onPressed: onAlternarSeta,
                child: Text('Seta: ${seta.rotulo}',
                    style: const TextStyle(color: Color(0xFF0369A1), fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _bonus('Ar ($qtdAr)', ferramenta == FerramentaBonus.ar, qtdAr > 0, FerramentaBonus.ar, onSelecionarAr, icAr),
              _bonus('Janela ($qtdJanela2x)', ferramenta == FerramentaBonus.janela2x, qtdJanela2x > 0,
                  FerramentaBonus.janela2x, onSelecionarJanela2x, icJan),
              _botao('Fases', false, onAbrirFases, icone: Icons.grid_view_rounded),
              _botao('Loja ($moedas)', false, onAbrirLoja, icone: Icons.storefront),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _bonus(String rot, bool ativo, bool pode, FerramentaBonus tipo, VoidCallback onTap, Widget ic) {
    final b = _botao(rot, ativo, onTap, custom: ic);
    if (!pode) return b;
    return Draggable<FerramentaBonus>(
      data: tipo,
      feedback: Material(
        color: Colors.transparent,
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF0369A1), width: 2)),
          child: Padding(padding: const EdgeInsets.all(8), child: ic),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.45, child: b),
      onDragUpdate: (d) => onArrastarAtualizar?.call(tipo, d.globalPosition),
      onDragEnd: (d) => d.wasAccepted ? onArrastarSoltar?.call(tipo, d.offset) : onArrastarCancelar?.call(),
      child: b,
    );
  }

  Widget _botao(String rot, bool ativo, VoidCallback onTap, {IconData? icone, Widget? custom}) {
    const ativa = Color(0xFF0369A1);
    final cor = ativo ? ativa : const Color(0xFF1F2937);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: ativo ? 0.55 : 0.28),
              borderRadius: BorderRadius.circular(10),
              border: ativo ? Border.all(color: ativa, width: 1.5) : null,
            ),
            child: Padding(padding: const EdgeInsets.all(6), child: custom ?? Icon(icone, color: cor, size: 30)),
          ),
          const SizedBox(height: 3),
          Text(rot, style: TextStyle(color: cor, fontSize: 12, fontWeight: FontWeight.w800)),
        ]),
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
                    padding: EdgeInsets.all(14), child: Icon(Icons.sentiment_satisfied_alt, color: Colors.white, size: 36)),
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

Future<void> abrirLojaMenuFase({
  required BuildContext context,
  required int moedas,
  required int qtdAr,
  required int qtdJanela2x,
  required void Function(int novoSaldo, int novoAr, int novaJanela) onAtualizarEstado,
  required Future<void> Function(bool isAr) onVerVideo,
}) {
  int saldo = moedas, ar = qtdAr, jan = qtdJanela2x;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF374151),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModal) {
        void comprar(int preco, VoidCallback fn) {
          if (saldo < preco) return;
          saldo -= preco;
          fn();
          onAtualizarEstado(saldo, ar, jan);
          setModal(() {});
        }

        Widget card(String tit, int qtd, int preco, VoidCallback onComprar, Future<void> Function() onVideo) =>
            DecoratedBox(
              decoration: BoxDecoration(color: const Color(0xFF4B5563), borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(tit, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      Text('Disponível: $qtd', style: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 12)),
                    ]),
                  ),
                  ElevatedButton(onPressed: saldo >= preco ? onComprar : null, child: Text('$preco m')),
                  const SizedBox(width: 6),
                  FilledButton.tonal(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await onVideo();
                    },
                    child: const Text('Vídeo +1'),
                  ),
                ]),
              ),
            );

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Loja de Objetos',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              Text('Moedas: $saldo', style: const TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 12),
            card('Ar-Condicionado (2 blocos)', ar, 25, () => comprar(25, () => ar++), () => onVerVideo(true)),
            const SizedBox(height: 8),
            card('Janela Dupla (2 blocos)', jan, 20, () => comprar(20, () => jan++), () => onVerVideo(false)),
          ]),
        );
      },
    ),
  );
}
