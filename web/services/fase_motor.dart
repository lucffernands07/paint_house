import '../capitulos/fase11a20.dart';
import '../capitulos/fase1a10.dart';
import 'bonus_regras.dart';

class ResultadoDeslize {
  final int linha, coluna;
  final bool andou, primeiroDeslize;
  final List<List<bool>> pintado;
  const ResultadoDeslize({
    required this.linha,
    required this.coluna,
    required this.andou,
    required this.primeiroDeslize,
    required this.pintado,
  });
}

class FaseMotor {
  static bool bloqueado(List<List<int>> grade, int linhas, int colunas, int r, int c) =>
      r < 0 || r >= linhas || c < 0 || c >= colunas || grade[r][c] != 0;

  static int duracaoAnimacaoMs(double velocidadePincel) =>
      (160 / velocidadePincel.clamp(0.5, 2.0)).round();

  static List<List<int>> montarMapa({
    required int fase,
    required int blocoFases,
    required int linhas,
    required int colunas,
  }) {
    final gNum = ((fase - 1) % 10) + 1;
    final base = (blocoFases == 2 || fase > 10)
        ? GeradorFase11a20.obterFase(gNum, linhas: linhas, colunas: colunas)
        : GeradorFase1a10.obterFase(gNum, linhas: linhas, colunas: colunas);
    final g = [
      for (int r = 0; r < linhas; r++)
        [
          for (int c = 0; c < colunas; c++) ...[
            ((r < base.length && c < base[r].length) ? base[r][c] : 0)
                .let((v) => v == 5 || (v >= 50 && v <= 53) ? 0 : v),
          ],
        ],
    ];
    if (fase > 1 && fase.isEven) {
      for (int r = 0; r < linhas; r++) {
        for (int c = 0; c < colunas ~/ 2; c++) {
          final e = colunas - 1 - c, t = g[r][c];
          g[r][c] = g[r][e];
          g[r][e] = t;
        }
      }
    }
    if (fase > 1) {
      final er = (fase * 2) % (linhas - 2) + 1, ec = (fase * 3) % (colunas - 2) + 1;
      if (g[er][ec] == 0) g[er][ec] = 3;
    }
    return g;
  }

  static (int, int) inicioLivre(List<List<int>> grade, int linhas, int colunas) {
    for (int r = 0; r < linhas; r++) {
      final c = grade[r].indexOf(0);
      if (c != -1) return (r, c);
    }
    return (0, 0);
  }

  static (int, int, int, int)? _arVizinho(List<List<int>> grade, int linhas, int colunas, int r, int c) {
    for (final (vDr, vDc) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
      final int arR = r + vDr, arC = c + vDc;
      if (arR < 0 || arR >= linhas || arC < 0 || arC >= colunas) continue;
      final int cod = grade[arR][arC];
      if (cod < 50 || cod > 53) continue;
      final seta = direcoesSeta.firstWhere((d) => d.codigo == cod, orElse: () => direcoesSeta.first);
      final blocos = <(int, int)>[(arR, arC)];
      for (final (bDr, bDc) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
        final int br = arR + bDr, bc = arC + bDc;
        if (br >= 0 && br < linhas && bc >= 0 && bc < colunas && grade[br][bc] == cod) {
          blocos.add((br, bc));
          break;
        }
      }
      int endR = arR, endC = arC;
      for (final (br, bc) in blocos) {
        final int nr = br + seta.dr, nc = bc + seta.dc;
        if (nr >= 0 && nr < linhas && nc >= 0 && nc < colunas && !bloqueado(grade, linhas, colunas, nr, nc)) {
          endR = br;
          endC = bc;
          break;
        }
      }
      return (seta.dr, seta.dc, endR, endC);
    }
    return null;
  }

  static ResultadoDeslize deslizar({
    required List<List<int>> grade,
    required List<List<bool>> pintado,
    required int linhas,
    required int colunas,
    required int linhaAtual,
    required int colunaAtual,
    required bool primeiroDeslize,
    required int dr,
    required int dc,
    double velocidadePincel = 1.0,
  }) {
    final copiaPintado = [for (final l in pintado) [...l]];
    int r = linhaAtual, c = colunaAtual, dDr = dr, dDc = dc, saltos = 0;
    bool andou = false, primeiro = primeiroDeslize;
    final limiteSaltos = velocidadePincel >= 1.5 ? 16 : 8;
    if (!primeiro && !bloqueado(grade, linhas, colunas, r, c)) {
      copiaPintado[r][c] = true;
      primeiro = true;
    }
    while (saltos < limiteSaltos) {
      bool moveu = false;
      while (!bloqueado(grade, linhas, colunas, r + dDr, c + dDc)) {
        r += dDr;
        c += dDc;
        copiaPintado[r][c] = true;
        andou = true;
        moveu = true;
      }
      final ar = _arVizinho(grade, linhas, colunas, r, c);
      if (ar != null) {
        final (sDr, sDc, fimR, fimC) = ar;
        final int sr = fimR + sDr, sc = fimC + sDc;
        if (!bloqueado(grade, linhas, colunas, sr, sc) && (sr != r || sc != c)) {
          r = sr;
          c = sc;
          copiaPintado[r][c] = true;
          andou = true;
          dDr = sDr;
          dDc = sDc;
          saltos++;
          continue;
        }
      }
      if (!moveu && saltos == 0) break;
      break;
    }
    return ResultadoDeslize(
      linha: r,
      coluna: c,
      andou: andou,
      primeiroDeslize: primeiro,
      pintado: copiaPintado,
    );
  }
}

extension _Let<T> on T {
  R let<R>(R Function(T) fn) => fn(this);
}
