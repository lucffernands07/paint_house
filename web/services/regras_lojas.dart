import 'package:flutter/material.dart';

class ItemLojaJogo {
  final String id, titulo, tipo;
  final int precoMoedas;
  const ItemLojaJogo({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.precoMoedas,
  });
}

class LojaRegras {
  static const String urlGooglePlayFull =
      'https://play.google.com/store/apps/details?id=com.example.paint_house';

  static const String tituloLoja = 'Loja';
  static const String rotuloMoedas = 'Moedas';
  static const String tituloPackPremium = 'Pack sem ads + Skins + Bonus';
  static const String subtituloPackPremium =
      'Sem anúncios • 2 Ar e 2 Janelas por fase • Todas as skins';
  static const String rotuloComprar = 'Comprar';
  static const String rotuloAdquirido = 'Ativo';

  static const List<ItemLojaJogo> itensMoedaJogo = [
    ItemLojaJogo(
      id: 'pincel_pinguim',
      titulo: 'Pincel Pinguim',
      tipo: 'pincel',
      precoMoedas: 450,
    ),
    ItemLojaJogo(
      id: 'bonus_vaso',
      titulo: 'Bonus Vaso',
      tipo: 'bonus_1x',
      precoMoedas: 380,
    ),
  ];

  static bool podeComprar(int moedas, int preco) => moedas >= preco;

  static int debitarMoedas(int moedas, int preco) =>
      podeComprar(moedas, preco) ? moedas - preco : moedas;
}

class _MoedaLojaPainter extends CustomPainter {
  final double tamanho;
  const _MoedaLojaPainter({this.tamanho = 18});

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final raio = (size.width < size.height ? size.width : size.height) / 2 - 1;
    canvas.drawCircle(centro, raio, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawCircle(
      centro,
      raio,
      Paint()
        ..color = const Color(0xFFFEF08A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(
      centro,
      raio * 0.65,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
  }

  @override
  bool shouldRepaint(covariant _MoedaLojaPainter oldDelegate) =>
      oldDelegate.tamanho != tamanho;
}

Future<void> abrirLojaMenuFase({
  required BuildContext context,
  required int moedas,
  required int qtdAr,
  required int qtdJanela2x,
  required void Function(int novoSaldo, int novoAr, int novaJanela) onAtualizarEstado,
  required Future<void> Function(bool isAr) onVerVideo,
  VoidCallback? onAbrirLojaGoogle,
}) {
  int saldo = moedas;
  final adquiridos = <String>{};

  Widget iconeItem(String tipo) {
    if (tipo == 'pincel') {
      return const Icon(Icons.brush_rounded, color: Color(0xFF0369A1), size: 24);
    }
    return const Icon(Icons.yard_rounded, color: Color(0xFF15803D), size: 24);
  }

  Widget botao3d({
    required String rotulo,
    required Color fundo,
    required Color sombra,
    required Color texto,
    required VoidCallback? onTap,
  }) {
    final ativo = onTap != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        boxShadow: ativo
            ? [BoxShadow(color: sombra, offset: const Offset(0, 3))]
            : null,
      ),
      child: SizedBox(
        height: 38,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: ativo ? fundo : const Color(0xFFE5E7EB),
            foregroundColor: ativo ? texto : const Color(0xFF9CA3AF),
            disabledBackgroundColor: const Color(0xFFE5E7EB),
            disabledForegroundColor: const Color(0xFF9CA3AF),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          ),
          onPressed: onTap,
          child: Text(
            rotulo,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
          ),
        ),
      ),
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFAF6F0),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          void comprarItem(ItemLojaJogo item) {
            if (adquiridos.contains(item.id) ||
                !LojaRegras.podeComprar(saldo, item.precoMoedas)) {
              return;
            }
            saldo = LojaRegras.debitarMoedas(saldo, item.precoMoedas);
            adquiridos.add(item.id);
            onAtualizarEstado(saldo, qtdAr, qtdJanela2x);
            setModal(() {});
          }

          Widget cardMoeda(ItemLojaJogo item) {
            final tem = adquiridos.contains(item.id);
            final pode = !tem && LojaRegras.podeComprar(saldo, item.precoMoedas);
            return DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
                boxShadow: const [
                  BoxShadow(color: Color(0xFFD1D5DB), offset: Offset(0, 3)),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF6F0),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: Center(child: iconeItem(item.tipo)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.titulo,
                        style: const TextStyle(
                          color: Color(0xFF3F2E26),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${item.precoMoedas}',
                          style: const TextStyle(
                            color: Color(0xFFB45309),
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 5),
                        CustomPaint(
                          size: const Size(18, 18),
                          painter: const _MoedaLojaPainter(tamanho: 18),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    botao3d(
                      rotulo: tem
                          ? LojaRegras.rotuloAdquirido
                          : LojaRegras.rotuloComprar,
                      fundo: tem
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFF59E0B),
                      sombra: tem
                          ? const Color(0xFF15803D)
                          : const Color(0xFFB45309),
                      texto: Colors.white,
                      onTap: pode ? () => comprarItem(item) : null,
                    ),
                  ],
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      LojaRegras.tituloLoja,
                      style: TextStyle(
                        color: Color(0xFF4A2E2B),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        boxShadow: const [
                          BoxShadow(color: Color(0xFFD1D5DB), offset: Offset(0, 2)),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${LojaRegras.rotuloMoedas}: $saldo',
                              style: const TextStyle(
                                color: Color(0xFF3F2E26),
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 6),
                            CustomPaint(
                              size: const Size(18, 18),
                              painter: const _MoedaLojaPainter(tamanho: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...LojaRegras.itensMoedaJogo.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: cardMoeda(item),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFB91C1C), width: 1.5),
                    boxShadow: const [
                      BoxShadow(color: Color(0xFFB91C1C), offset: Offset(0, 4)),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.pop(ctx);
                      onAbrirLojaGoogle?.call();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.diamond_rounded, color: Colors.white, size: 28),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  LojaRegras.tituloPackPremium,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  LojaRegras.subtituloPackPremium,
                                  style: TextStyle(
                                    color: Color(0xFFFFEDD5),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.open_in_new_rounded, color: Colors.white, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
