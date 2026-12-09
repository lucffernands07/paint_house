import 'dart:math';

enum TipoObstaculo { porta, janela, madeira, jardineira, ralo }

class ObstaculoGrade {
  final TipoObstaculo tipo;
  final int linha;
  final int coluna;
  final int largura;
  final int altura;

  const ObstaculoGrade({
    required this.tipo,
    required this.linha,
    required this.coluna,
    required this.largura,
    required this.altura,
  });
}

class FaseGerada {
  final int numeroFase;
  final int capitulo;
  final int linhas;
  final int colunas;
  final int inicioLinha;
  final int inicioColuna;
  final List<ObstaculoGrade> obstaculos;

  const FaseGerada({
    required this.numeroFase,
    required this.capitulo,
    required this.linhas,
    required this.colunas,
    required this.inicioLinha,
    required this.inicioColuna,
    required this.obstaculos,
  });
}

class GeradorFase1a10 {
  static const int linhas = 7;
  static const int colunas = 6;

  static const List<(int, int)> _dirs = [
    (-1, 0),
    (1, 0),
    (0, -1),
    (0, 1),
  ];

  static FaseGerada gerar({required int numeroFase, required int capitulo}) {
    final faseClamp = numeroFase.clamp(1, 10);
    final limiteObstaculos = faseClamp <= 3 ? 4 : (faseClamp <= 7 ? 5 : 6);

    for (int tentativa = 0; tentativa < 100; tentativa++) {
      final rng = Random(capitulo * 1000 + faseClamp * 67 + tentativa);
      final bloqueado = List.generate(linhas, (_) => List.filled(colunas, false));
      final visitado = List.generate(linhas, (_) => List.filled(colunas, false));
      final obstaculos = <ObstaculoGrade>[];

      int r = 0;
      int c = 0;
      visitado[r][c] = true;

      // Calcula e ajusta obstáculos antes da fase iniciar com base nas repetições do caminho
      for (int passo = 0; passo < 120 && obstaculos.length < limiteObstaculos; passo++) {
        final (dr, dc) = _dirs[rng.nextInt(4)];
        final nr = r + dr;
        final nc = c + dc;

        if (nr < 0 || nc < 0 || nr >= linhas || nc >= colunas) continue;
        if (bloqueado[nr][nc]) continue;

        if (visitado[nr][nc]) {
          final candR = r;
          final candC = c;
          final podeAjustar = !(candR == 0 && candC == 0) && !bloqueado[candR][candC];

          if (podeAjustar) {
            bloqueado[candR][candC] = true;
            if (_temCelulaIsolada(bloqueado)) {
              bloqueado[candR][candC] = false;
            } else {
              obstaculos.add(
                ObstaculoGrade(
                  tipo: _tipoObstaculo(obstaculos.length),
                  linha: candR,
                  coluna: candC,
                  largura: 1,
                  altura: 1,
                ),
              );
              r = 0;
              c = 0;
              continue;
            }
          }
        }

        r = nr;
        c = nc;
        visitado[r][c] = true;
      }

      if (!bloqueado[0][0] && _validaConclusao100(bloqueado, 0, 0)) {
        return FaseGerada(
          numeroFase: faseClamp,
          capitulo: capitulo,
          linhas: linhas,
          colunas: colunas,
          inicioLinha: 0,
          inicioColuna: 0,
          obstaculos: obstaculos,
        );
      }
    }

    return const FaseGerada(
      numeroFase: 1,
      capitulo: 1,
      linhas: linhas,
      colunas: colunas,
      inicioLinha: 0,
      inicioColuna: 0,
      obstaculos: [
        ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: 1, coluna: 2, largura: 1, altura: 1),
        ObstaculoGrade(tipo: TipoObstaculo.janela, linha: 3, coluna: 4, largura: 1, altura: 1),
        ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: 5, coluna: 1, largura: 1, altura: 1),
      ],
    );
  }

  static TipoObstaculo _tipoObstaculo(int index) {
    return switch (index % 3) {
      0 => TipoObstaculo.madeira,
      1 => TipoObstaculo.janela,
      _ => TipoObstaculo.jardineira,
    };
  }

  static bool _temCelulaIsolada(List<List<bool>> bloqueado) {
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (bloqueado[r][c]) continue;
        int livres = 0;
        for (final (dr, dc) in _dirs) {
          final nr = r + dr;
          final nc = c + dc;
          if (nr >= 0 && nr < linhas && nc >= 0 && nc < colunas && !bloqueado[nr][nc]) {
            livres++;
          }
        }
        if (livres == 0) return true;
      }
    }
    return false;
  }

  static bool _validaConclusao100(List<List<bool>> bloqueado, int sr, int sc) {
    int totalLivres = 0;
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (!bloqueado[r][c]) totalLivres++;
      }
    }
    if (totalLivres <= 1) return true;

    final pintado = List.generate(linhas, (_) => List.filled(colunas, false));
    pintado[sr][sc] = true;

    final visitadosEstado = <String>{};
    int passos = 0;

    bool dfs(int r, int c, int pintadasAtual) {
      if (pintadasAtual == totalLivres) return true;
      passos++;
      if (passos > 15000) return false;

      final chave = '$r,$c,$pintadasAtual';
      if (visitadosEstado.contains(chave)) return false;
      visitadosEstado.add(chave);

      for (final (dr, dc) in _dirs) {
        int nr = r;
        int nc = c;
        final pintadasAgora = <(int, int)>[];

        while (true) {
          final tr = nr + dr;
          final tc = nc + dc;
          if (tr < 0 || tc < 0 || tr >= linhas || tc >= colunas) break;
          if (bloqueado[tr][tc]) break;
          nr = tr;
          nc = tc;
          if (!pintado[nr][nc]) {
            pintado[nr][nc] = true;
            pintadasAgora.add((nr, nc));
          }
        }

        if ((nr != r || nc != c) && dfs(nr, nc, pintadasAtual + pintadasAgora.length)) {
          return true;
        }

        for (final (pr, pc) in pintadasAgora) {
          pintado[pr][pc] = false;
        }
      }

      return false;
    }

    return dfs(sr, sc, 1);
  }

  static List<List<int>> obterFase(int numeroFase, {int linhas = 7, int colunas = 6}) {
    final fase = gerar(numeroFase: numeroFase, capitulo: 1);
    final matriz = List.generate(linhas, (_) => List.filled(colunas, 0));

    for (final obs in fase.obstaculos) {
      final codigo = switch (obs.tipo) {
        TipoObstaculo.madeira => 1,
        TipoObstaculo.porta => 1,
        TipoObstaculo.janela => 2,
        TipoObstaculo.jardineira => 3,
        TipoObstaculo.ralo => 4,
      };
      for (int r = obs.linha; r < obs.linha + obs.altura && r < linhas; r++) {
        for (int c = obs.coluna; c < obs.coluna + obs.largura && c < colunas; c++) {
          if (r >= 0 && c >= 0) {
            matriz[r][c] = codigo;
          }
        }
      }
    }
    return matriz;
  }
}
