import 'save_local.dart';

class CompraPremium {
  static const int qtdArPremium = 2;
  static const int qtdJanelaPremium = 2;
  static const String urlLojaExterna = 'https://exemplo.com/pack-premium';

  static bool estaAtivo() {
    final dados = SaveLocal.carregar();
    return dados['premiumAtivo'] == true;
  }

  static void ativarLocalmente({
    required int maiorFase,
    required int moedas,
    required Map<int, int> estrelas,
    required Set<String> bonusUsado,
  }) {
    final atual = SaveLocal.carregar();
    SaveLocal.salvar(
      maiorFase: maiorFase,
      moedas: moedas,
      estrelas: estrelas,
      bonusUsado: bonusUsado,
      extra: {
        ...atual,
        'premiumAtivo': true,
      },
    );
  }
}
