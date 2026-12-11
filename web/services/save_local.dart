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
    int? maiorFase,
    int? moedas,
    Map<int, int>? estrelas,
    Set<String>? bonusUsado,
    bool? somAtivado,
    bool? vibracaoAtivada,
    double? velocidadePincel,
  }) {
    try {
      final atual = carregar();
      final estAtual = {
        for (final e in ((atual['estrelas'] as Map<String, dynamic>?) ?? {}).entries)
          if (int.tryParse(e.key) != null && e.value is int) int.parse(e.key): e.value as int,
      };
      final bonusAtual = ((atual['bonusUsado'] as List<dynamic>?) ?? const []).map((e) => '$e').toSet();
      final estFinal = estrelas ?? estAtual;
      final bonusFinal = bonusUsado ?? bonusAtual;

      html.window.localStorage[_chave] = jsonEncode({
        'maiorFase': maiorFase ?? (atual['maiorFase'] as int? ?? 1),
        'moedas': moedas ?? (atual['moedas'] as int? ?? 50),
        'estrelas': {for (final e in estFinal.entries) '${e.key}': e.value},
        'bonusUsado': bonusFinal.toList(),
        'somAtivado': somAtivado ?? (atual['somAtivado'] as bool? ?? true),
        'vibracaoAtivada': vibracaoAtivada ?? (atual['vibracaoAtivada'] as bool? ?? true),
        'velocidadePincel': velocidadePincel ?? ((atual['velocidadePincel'] as num?)?.toDouble() ?? 1.0),
      });
    } catch (_) {}
  }
}
