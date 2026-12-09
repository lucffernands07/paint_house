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
    required this.onAbrirLoja,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFD1D5DB),
        border: Border(top: BorderSide(color: Color(0xFF9CA3AF), width: 1.5)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ferramenta != FerramentaBonus.nenhuma)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Toque na grade',
                  style: TextStyle(color: Color(0xFF1F2937), fontSize: 12, fontWeight: FontWeight.w600),
                ),
                TextButton(
                  onPressed: onAlternarOrientacao,
                  child: Text(
                    horizontal ? 'Horizontal' : 'Vertical',
                    style: const TextStyle(color: Color(0xFF1E3A8A), fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                if (ferramenta == FerramentaBonus.ar)
                  TextButton(
                    onPressed: onAlternarSeta,
                    child: Text(
                      'Seta: ${direcoesSeta[indiceSeta].rotulo}',
                      style: const TextStyle(color: Color(0xFF0369A1), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _iconeRodape(
                img: 'icons/bonus-object.png',
                icone: Icons.ac_unit,
                rotulo: 'Ar ($qtdAr)',
                ativo: ferramenta == FerramentaBonus.ar,
                onTap: onSelecionarAr,
              ),
              _iconeRodape(
                img: null,
                icone: Icons.window,
                rotulo: 'Janela ($qtdJanela2x)',
                ativo: ferramenta == FerramentaBonus.janela2x,
                onTap: onSelecionarJanela2x,
              ),
              _iconeRodape(
                img: null,
                icone: Icons.storefront,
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

  Widget _iconeRodape({
    required String? img,
    required IconData icone,
    required String rotulo,
    required bool ativo,
    required VoidCallback onTap,
  }) {
    const corTexto = Color(0xFF1F2937);
    const corDestaque = Color(0xFF0284C7);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: ativo
                  ? BoxDecoration(
                      color: corDestaque.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
              child: img != null
                  ? Image.network(
                      img,
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        icone,
                        color: ativo ? corDestaque : corTexto,
                        size: 22,
                      ),
                    )
                  : Icon(
                      icone,
                      color: ativo ? corDestaque : corTexto,
                      size: 22,
                    ),
            ),
            const SizedBox(height: 2),
            Text(
              rotulo,
              style: TextStyle(
                color: ativo ? corDestaque : corTexto,
                fontSize: 11,
                fontWeight: FontWeight.w700,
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
        void comprar(int preco, void Function() aplicar) {
          if (saldoLocal < preco) return;
          saldoLocal -= preco;
          aplicar();
          onAtualizarEstado(saldoLocal, arLocal, janelaLocal);
          setModal(() {});
        }

        Widget card(String titulo, int qtd, int preco, VoidCallback onComprar, Future<void> Function() onVideo) {
          return Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF4B5563),
              borderRadius: BorderRadius.circular(12),
            ),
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
                  const Text(
                    'Loja de Objetos',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Moedas: $saldoLocal',
                    style: const TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              card('Ar-Condicionado (2 blocos)', arLocal, 25, () => comprar(25, () => arLocal++), () => onVerVideo(true)),
              const SizedBox(height: 8),
              card('Janela Dupla (2 blocos)', janelaLocal, 20, () => comprar(20, () => janelaLocal++), () => onVerVideo(false)),
            ],
          ),
        );
      },
    ),
  );
}
