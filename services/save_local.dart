import 'dart:convert';
import 'dart:html' as html;

class SaveLocal {
  static const _chave = 'paint_house_save_v1';

  static Map<String, dynamic> carregar() {
    try {
      final raw = html.window.localStorage[_chave];
      return (raw != null && raw.isNotEmpty) ? jsonDecode(raw) as Map<String, dynamic> : {};
    } catch (_) {
      return {};
    }
  }

  static void salvar({
    required int maiorFase,
    required int moedas,
    required Map<int, int> estrelas,
    required Set<String> bonusUsado,
  }) {
    try {
      html.window.localStorage[_chave] = jsonEncode({
        'maiorFase': maiorFase,
        'moedas': moedas,
        'estrelas': {for (final e in estrelas.entries) '${e.key}': e.value},
        'bonusUsado': bonusUsado.toList(),
      });
    } catch (_) {}
  }
}
