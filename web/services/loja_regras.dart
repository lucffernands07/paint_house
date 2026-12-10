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
