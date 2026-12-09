import 'package:flutter/material.dart';

enum FerramentaBonus { nenhuma, ar, janela2x }

class DirecaoSeta {
  final int dr;
  final int dc;
  final int codigo;
  final String rotulo;

  const DirecaoSeta({
    required this.dr,
    required this.dc,
    required this.codigo,
    required this.rotulo,
  });
}

const List<DirecaoSeta> direcoesSeta = [
  DirecaoSeta(dr: 0, dc: 1, codigo: 50, rotulo: 'Direita'),
  DirecaoSeta(dr: 0, dc: -1, codigo: 51, rotulo: 'Esquerda'),
  DirecaoSeta(dr: 1, dc: 0, codigo: 52, rotulo: 'Baixo'),
  DirecaoSeta(dr: -1, dc: 0, codigo: 53, rotulo: 'Cima'),
];

Widget _estrelasRow(int estrelas, {double tamanho = 48, double espaco = 6}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(3, (i) {
      final ativa = i < estrelas;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: espaco),
        child: Icon(
          Icons.star_rounded,
          size: tamanho > 30 && i == 1 ? tamanho * 1.25 : tamanho,
          color: ativa ? const Color(0xFFFBBF24) : const Color(0xFFE5E7EB),
        ),
      );
    }),
  );
}

Widget _badgeMoedas(int valor, {String prefixo = ''}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFE5E7EB)),
      boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.monetization_on, color: Color(0xFFF59E0B), size: 20),
        const SizedBox(width: 6),
        Text(
          '$prefixo$valor',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF3F2E26)),
        ),
      ],
    ),
  );
}

class _JanelaCasaIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final full = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(full, const Radius.circular(4)),
      Paint()..color = const Color(0xFF2B3554),
    );
    final vidro = full.deflate(size.width * 0.15);
    canvas.drawRect(vidro, Paint()..color = const Color(0xFF9EC5F8));

    final reflexo = Path()
      ..moveTo(vidro.left + vidro.width * 0.2, vidro.bottom)
      ..lineTo(vidro.left + vidro.width * 0.55, vidro.bottom)
      ..lineTo(vidro.right - vidro.width * 0.15, vidro.top)
      ..lineTo(vidro.left + vidro.width * 0.45, vidro.top)
      ..close();
    canvas.drawPath(reflexo, Paint()..color = const Color(0x88FFFFFF));
  }

  @override
  bool shouldRepaint(covariant _JanelaCasaIconPainter oldDelegate) => false;
}

class MenuFase extends StatelessWidget {
  final int moedas;
  final int qtdAr;
  final int qtdJanela2x;
  final bool horizontal;
  final int indiceSeta;
  final FerramentaBonus ferramenta;
  final VoidCallback onAlternarOrientacao;
  final VoidCallback onAlternarSeta;
  final VoidCallback onSelecionarAr;
  final VoidCallback onSelecionarJanela2x;
  final VoidCallback onAbrirFases;
  final VoidCallback onAbrirLoja;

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
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFFBBF24),
        border: Border(top: BorderSide(color: Color(0xFFD97706), width: 2)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ferramenta != FerramentaBonus.nenhuma)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Toque na grade',
                  style: TextStyle(color: Color(0xFF1F2937), fontSize: 13, fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: onAlternarOrientacao,
                  child: Text(
                    horizontal ? 'Horizontal' : 'Vertical',
                    style: const TextStyle(color: Color(0xFF1E3A8A), fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
                if (ferramenta == FerramentaBonus.ar)
                  TextButton(
                    onPressed: onAlternarSeta,
                    child: Text(
                      'Seta: ${direcoesSeta[indiceSeta].rotulo}',
                      style: const TextStyle(color: Color(0xFF0369A1), fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _itemMenu(
                img: 'icons/bonus-object.png',
                icone: Icons.ac_unit,
                customIcon: null,
                rotulo: 'Ar ($qtdAr)',
                ativo: ferramenta == FerramentaBonus.ar,
                onTap: onSelecionarAr,
              ),
              _itemMenu(
                img: null,
                icone: Icons.window,
                customIcon: CustomPaint(
                  size: const Size(32, 32),
                  painter: _JanelaCasaIconPainter(),
                ),
                rotulo: 'Janela ($qtdJanela2x)',
                ativo: ferramenta == FerramentaBonus.janela2x,
                onTap: onSelecionarJanela2x,
              ),
              _itemMenu(
                img: null,
                icone: Icons.grid_view_rounded,
                customIcon: null,
                rotulo: 'Fases',
                ativo: false,
                onTap: onAbrirFases,
              ),
              _itemMenu(
                img: null,
                icone: Icons.storefront,
                customIcon: null,
                rotulo: 'Loja ($moedas)',
                ativo: false,
                onTap: onAbrirLoja,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _itemMenu({
    required String? img,
    required IconData icone,
    required Widget? customIcon,
    required String rotulo,
    required bool ativo,
    required VoidCallback onTap,
  }) {
    const corTexto = Color(0xFF1F2937);
    const corDestaque = Color(0xFF0369A1);
    final corIcone = ativo ? corDestaque : corTexto;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: ativo ? 0.55 : 0.28),
                borderRadius: BorderRadius.circular(10),
                border: ativo ? Border.all(color: corDestaque, width: 1.5) : null,
              ),
              child: customIcon ??
                  (img != null
                      ? Image.network(
                          img,
                          width: 34,
                          height: 34,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(icone, color: corIcone, size: 32),
                        )
                      : Icon(icone, color: corIcone, size: 32)),
            ),
            const SizedBox(height: 4),
            Text(
              rotulo,
              style: TextStyle(color: corIcone, fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class TelaConclusaoFase extends StatelessWidget {
  final int faseConcluida;
  final int estrelas;
  final int moedasGanhas;
  final int moedasTotais;
  final VoidCallback onProximaFase;
  final VoidCallback onRepetir;
  final VoidCallback onVoltarInicio;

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
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFAF6F0).withValues(alpha: 0.96),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: SafeArea(
        child: Column(
          children: [
            Align(alignment: Alignment.centerRight, child: _badgeMoedas(moedasTotais)),
            const Spacer(),
            _estrelasRow(estrelas, tamanho: 48),
            const SizedBox(height: 12),
            Text(
              'FASE $faseConcluida',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Color(0xFF78685E),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [BoxShadow(color: Color(0xFFB91C1C), offset: Offset(0, 5))],
              ),
              child: const Icon(Icons.sentiment_satisfied_alt, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B),
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [BoxShadow(color: Color(0xFFB45309), offset: Offset(0, 4))],
              ),
              child: const Text(
                'Concluída!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 14),
            _badgeMoedas(moedasGanhas, prefixo: '+'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: onProximaFase,
                child: const Text('Próxima fase', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _btnSecundario(Icons.refresh, onRepetir),
                const SizedBox(width: 12),
                _btnSecundario(Icons.home, onVoltarInicio),
              ],
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _btnSecundario(IconData icone, VoidCallback onTap) {
    return Expanded(
      child: SizedBox(
        height: 50,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF4B5563),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: onTap,
          child: Icon(icone, size: 26),
        ),
      ),
    );
  }
}

class TelaSelecaoFases extends StatelessWidget {
  final int totalFases;
  final int faseAtual;
  final Map<int, int> estrelasPorFase;
  final ValueChanged<int> onSelecionarFase;
  final VoidCallback onFechar;

  const TelaSelecaoFases({
    super.key,
    this.totalFases = 28,
    required this.faseAtual,
    required this.estrelasPorFase,
    required this.onSelecionarFase,
    required this.onFechar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFAF6F0).withValues(alpha: 0.98),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Text(
                    'Fases',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF4A2E2B)),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: onFechar,
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Color(0x18000000), blurRadius: 6)],
                        ),
                        child: const Icon(Icons.close, color: Color(0xFF4B5563)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.92,
                ),
                itemCount: totalFases,
                itemBuilder: (ctx, idx) {
                  final numero = idx + 1;
                  final estrelas = estrelasPorFase[numero] ?? 0;
                  final ehAtual = numero == faseAtual;
                  final corFundo = ehAtual
                      ? const Color(0xFFEF4444)
                      : estrelas > 0
                          ? Colors.white
                          : const Color(0xFFF3EFEA);
                  final corTexto = ehAtual
                      ? Colors.white
                      : estrelas > 0
                          ? const Color(0xFF3F2E26)
                          : const Color(0xFF8C7A70);

                  return InkWell(
                    onTap: () => onSelecionarFase(numero),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: corFundo,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: ehAtual ? const Color(0xFFB91C1C) : const Color(0x1A000000),
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$numero',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: corTexto),
                          ),
                          if (estrelas > 0) ...[
                            const SizedBox(height: 4),
                            _estrelasRow(estrelas, tamanho: 15, espaco: 1),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> abrirLojaMenuFase({
  required BuildContext context,
  required int moedas,
  required int qtdAr,
  required int qtdJanela2x,
  required void Function(int novoSaldo, int novoAr, int novaJanela) onAtualizarEstado,
  required Future<void> Function(bool isAr) onVerVideo,
}) {
  int saldoLocal = moedas;
  int arLocal = qtdAr;
  int janelaLocal = qtdJanela2x;

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF374151),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModal) {
        void comprar(int preco, VoidCallback aplicar) {
          if (saldoLocal < preco) return;
          saldoLocal -= preco;
          aplicar();
          onAtualizarEstado(saldoLocal, arLocal, janelaLocal);
          setModal(() {});
        }

        Widget card(String titulo, int qtd, int preco, VoidCallback onComprar, Future<void> Function() onVideo) {
          return Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFF4B5563), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      Text('Disponível: $qtd', style: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 12)),
                    ],
                  ),
                ),
                ElevatedButton(onPressed: saldoLocal >= preco ? onComprar : null, child: Text('$preco m')),
                const SizedBox(width: 6),
                FilledButton.tonal(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await onVideo();
                  },
                  child: const Text('Vídeo +1'),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Loja de Objetos',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('Moedas: $saldoLocal',
                      style: const TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              card('Ar-Condicionado (2 blocos)', arLocal, 25, () => comprar(25, () => arLocal++),
                  () => onVerVideo(true)),
              const SizedBox(height: 8),
              card('Janela Dupla (2 blocos)', janelaLocal, 20, () => comprar(20, () => janelaLocal++),
                  () => onVerVideo(false)),
            ],
          ),
        );
      },
    ),
  );
}
