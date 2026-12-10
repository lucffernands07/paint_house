import 'avisos.dart';

enum FerramentaBonus { nenhuma, ar, janela2x }

class DirecaoSeta {
  final int dr, dc, codigo;
  final String rotulo;
  const DirecaoSeta({
    required this.dr,
    required this.dc,
    required this.codigo,
    required this.rotulo,
  });
}

const List<DirecaoSeta> direcoesSeta = [
  DirecaoSeta(dr: 0, dc: -1, codigo: 51, rotulo: 'Esquerda'),
  DirecaoSeta(dr: 0, dc: 1, codigo: 50, rotulo: 'Direita'),
  DirecaoSeta(dr: -1, dc: 0, codigo: 53, rotulo: 'Cima'),
  DirecaoSeta(dr: 1, dc: 0, codigo: 52, rotulo: 'Baixo'),
];

class ResultadoBonus {
  final List<List<int>> grade;
  final Set<(int, int)> celulas;
  const ResultadoBonus({required this.grade, required this.celulas});
}

class BonusRegras {
  static Set<(int, int)> ocupadas(FerramentaBonus f, int r1, int c1) =>
      f == FerramentaBonus.ar ? {(r1, c1), (r1, c1 + 1)} : {(r1, c1)};

  static String? validar({
    required FerramentaBonus ferramenta,
    required int r1,
    required int c1,
    required int linhas,
    required int colunas,
    required int qtdDisponivel,
    required List<List<int>> grade,
    required int pincelLinha,
    required int pincelColuna,
    required Set<(int, int)> bonusGrade,
  }) {
    final isAr = ferramenta == FerramentaBonus.ar;
    final c2 = isAr ? c1 + 1 : c1;
    if (qtdDisponivel <= 0 || r1 < 0 || c1 < 0 || r1 >= linhas || c2 >= colunas) {
      return Avisos.semEspaco;
    }
    final ocp = ocupadas(ferramenta, r1, c1);
    for (final (r, c) in ocp) {
      if (grade[r][c] != 0 || (r == pincelLinha && c == pincelColuna)) {
        return Avisos.celulaOcupada;
      }
    }
    for (final (r, c) in ocp) {
      for (final (dr, dc) in const [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
        final nr = r + dr, nc = c + dc;
        if (!ocp.contains((nr, nc)) &&
            !bonusGrade.contains((nr, nc)) &&
            nr >= 0 &&
            nr < linhas &&
            nc >= 0 &&
            nc < colunas &&
            grade[nr][nc] != 0) {
          return Avisos.encostoInvalido;
        }
      }
    }
    return null;
  }

  static ResultadoBonus aplicarBonus({
    required FerramentaBonus ferramenta,
    required int r1,
    required int c1,
    required int codigo,
    required List<List<int>> grade,
  }) {
    final celulas = ocupadas(ferramenta, r1, c1);
    final novaGrade = [
      for (int r = 0; r < grade.length; r++)
        [
          for (int c = 0; c < grade[r].length; c++)
            celulas.contains((r, c)) ? codigo : grade[r][c],
        ],
    ];
    return ResultadoBonus(grade: novaGrade, celulas: celulas);
  }
}
