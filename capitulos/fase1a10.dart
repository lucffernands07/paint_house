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

  static const Map<int, List<ObstaculoGrade>> _layoutsGarantidos = {
    1: [
      ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: 1, coluna: 0, largura: 2, altura: 1),
      ObstaculoGrade(tipo: TipoObstaculo.janela, linha: 2, coluna: 5, largura: 1, altura: 2),
      ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: 5, coluna: 1, largura: 2, altura: 1),
    ],
    2: [
      ObstaculoGrade(tipo: TipoObstaculo.janela, linha: 1, coluna: 0, largura: 1, altura: 2),
      ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: 3, coluna: 4, largura: 2, altura: 1),
      ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: 5, coluna: 3, largura: 2, altura: 1),
    ],
    3: [
      ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: 1, coluna: 4, largura: 2, altura: 1),
      ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: 3, coluna: 0, largura: 2, altura: 1),
      ObstaculoGrade(tipo: TipoObstaculo.janela, linha: 4, coluna: 5, largura: 1, altura: 2),
    ],
    4: [
      ObstaculoGrade(tipo: TipoObstaculo.janela, linha: 2, coluna: 0, largura: 1, altura: 2),
      ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: 2, coluna: 4, largura: 2, altura: 1),
      ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: 5, coluna: 0, largura: 2, altura: 1),
    ],
    5: [
      ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: 1, coluna: 0, largura: 2, altura: 1),
      ObstaculoGrade(tipo: TipoObstaculo.janela, linha: 3, coluna: 5, largura: 1, altura: 2),
      ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: 5, coluna: 4, largura: 2, altura: 1),
    ],
  };

  static FaseGerada gerar({required int numeroFase, required int capitulo}) {
    final faseClamp = numeroFase.clamp(1, 10);
    final alvoObstaculos = faseClamp <= 3 ? 5 : (faseClamp <= 7 ? 6 : 7);

    for (int tentativa = 0; tentativa < 160; tentativa++) {
      final rng = Random(capitulo * 1000 + faseClamp * 31 + tentativa);
      final bloqueado = List.generate(linhas, (_) => List.filled(colunas, false));
      final obstaculos = <ObstaculoGrade>[];
      int celulasBloqueadas = 0;

      bool podeColocar(int r, int c, int h, int w) {
        if (r < 0 || c < 0 || r + h > linhas || c + w > colunas) return false;
        for (int i = r; i < r + h; i++) {
          for (int j = c; j < c + w; j++) {
            if (bloqueado[i][j]) return false;
          }
        }
        return true;
      }

      void marcar(int r, int c, int h, int w) {
        for (int i = r; i < r + h; i++) {
          for (int j = c; j < c + w; j++) {
            if (!bloqueado[i][j]) {
              bloqueado[i][j] = true;
              celulasBloqueadas++;
            }
          }
        }
      }

      const startR = 0;
      const startC = 0;
      bloqueado[startR][startC] = false;

      int guard = 0;
      while (celulasBloqueadas < alvoObstaculos && guard < 90) {
        guard++;
        final escolha = rng.nextInt(3);
        if (escolha == 0) {
          // Madeira 1x2
          final r = rng.nextInt(linhas);
          final c = rng.nextInt(colunas - 1);
          if ((r == startR && c == startC) || (r == startR && c + 1 == startC)) continue;
          if (podeColocar(r, c, 1, 2)) {
            marcar(r, c, 1, 2);
            obstaculos.add(
              ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: r, coluna: c, largura: 2, altura: 1),
            );
          }
        } else if (escolha == 1) {
          // Jardineira 1x2
          final r = 1 + rng.nextInt(linhas - 1);
          final c = rng.nextInt(colunas - 1);
          if ((r == startR && c == startC) || (r == startR && c + 1 == startC)) continue;
          if (podeColocar(r, c, 1, 2)) {
            marcar(r, c, 1, 2);
            obstaculos.add(
              ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: r, coluna: c, largura: 2, altura: 1),
            );
          }
        } else {
          // Janela 2x1
          final r = rng.nextInt(linhas - 1);
          final c = rng.nextInt(colunas);
          if ((r == startR && c == startC) || (r + 1 == startR && c == startC)) continue;
          if (podeColocar(r, c, 2, 1)) {
            marcar(r, c, 2, 1);
            obstaculos.add(
              ObstaculoGrade(tipo: TipoObstaculo.janela, linha: r, coluna: c, largura: 1, altura: 2),
            );
          }
        }
      }

      if (!_passaFiltroRapido(bloqueado, startR, startC)) continue;

      if (_podeConcluir100(bloqueado, startR, startC)) {
        return FaseGerada(
          numeroFase: faseClamp,
          capitulo: capitulo,
          linhas: linhas,
          colunas: colunas,
          inicioLinha: startR,
          inicioColuna: startC,
          obstaculos: obstaculos,
        );
      }
    }

    final chaveFallback = ((faseClamp - 1) % _layoutsGarantidos.length) + 1;
    return FaseGerada(
      numeroFase: faseClamp,
      capitulo: capitulo,
      linhas: linhas,
      colunas: colunas,
      inicioLinha: 0,
      inicioColuna: 0,
      obstaculos: _layoutsGarantidos[chaveFallback] ?? _layoutsGarantidos[1]!,
    );
  }

  static bool _passaFiltroRapido(List<List<bool>> bloqueado, int sr, int sc) {
    int deadEnds = 0;
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (bloqueado[r][c]) continue;
        int vizinhosLivres = 0;
        for (final (dr, dc) in _dirs) {
          final nr = r + dr;
          final nc = c + dc;
          if (nr >= 0 && nr < linhas && nc >= 0 && nc < colunas && !bloqueado[nr][nc]) {
            vizinhosLivres++;
          }
        }
        if (vizinhosLivres == 0) return false;
        if (vizinhosLivres == 1 && (r != sr || c != sc)) {
          deadEnds++;
          if (deadEnds > 2) return false;
        }
      }
    }
    return true;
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

  static bool _podeConcluir100(List<List<bool>> bloqueado, int sr, int sc) {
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
      if (passos > 6000) return false;

      final chave = '$r,$c,$pintadasAtual';
      if (visitadosEstado.contains(chave)) return false;
      visitadosEstado.add(chave);

      for (final (dr, dc) in _dirs) {
        int nr = r;
        int nc = c;
        final marcadasAgora = <(int, int)>[];

        while (true) {
          final nextR = nr + dr;
          final nextC = nc + dc;
          if (nextR < 0 || nextC < 0 || nextR >= linhas || nextC >= colunas) break;
          if (bloqueado[nextR][nextC]) break;
          nr = nextR;
          nc = nextC;
          if (!pintado[nr][nc]) {
            pintado[nr][nc] = true;
            marcadasAgora.add((nr, nc));
          }
        }

        if ((nr != r || nc != c) && dfs(nr, nc, pintadasAtual + marcadasAgora.length)) {
          return true;
        }

        for (final (pr, pc) in marcadasAgora) {
          pintado[pr][pc] = false;
        }
      }

      return false;
    }

    return dfs(sr, sc, 1);
  }
}
