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

  static FaseGerada gerar({required int numeroFase, required int capitulo}) {
    final faseClamp = numeroFase.clamp(1, 10);

    for (int tentativa = 0; tentativa < 120; tentativa++) {
      final rng = Random(capitulo * 1000 + faseClamp * 31 + tentativa);
      final bloqueado = List.generate(linhas, (_) => List.filled(colunas, false));
      final obstaculos = <ObstaculoGrade>[];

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
            bloqueado[i][j] = true;
          }
        }
      }

      // Janela vertical (2x1)
      const janH = 2;
      const janW = 1;
      final janRow = 1 + rng.nextInt(2);
      final janCol = 3 + rng.nextInt(2);
      if (podeColocar(janRow, janCol, janH, janW)) {
        marcar(janRow, janCol, janH, janW);
        obstaculos.add(
          ObstaculoGrade(
            tipo: TipoObstaculo.janela,
            linha: janRow,
            coluna: janCol,
            largura: janW,
            altura: janH,
          ),
        );
      }

      // 1 jardineira ou viga de madeira (mantendo espaços largos para deslizar)
      final w = 2;
      final r = 3 + rng.nextInt(2);
      final c = 1 + rng.nextInt(2);
      if (podeColocar(r, c, 1, w)) {
        marcar(r, c, 1, w);
        obstaculos.add(
          ObstaculoGrade(
            tipo: TipoObstaculo.jardineira,
            linha: r,
            coluna: c,
            largura: w,
            altura: 1,
          ),
        );
      }

      const startR = 0;
      const startC = 0;
      if (bloqueado[startR][startC]) continue;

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

    // Fallback garantido 100% concluível
    return const FaseGerada(
      numeroFase: 1,
      capitulo: 1,
      linhas: linhas,
      colunas: colunas,
      inicioLinha: 0,
      inicioColuna: 0,
      obstaculos: [
        ObstaculoGrade(tipo: TipoObstaculo.janela, linha: 1, coluna: 4, largura: 1, altura: 2),
        ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: 4, coluna: 2, largura: 2, altura: 1),
      ],
    );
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
    final h = bloqueado.length;
    final w = bloqueado[0].length;
    int totalLivres = 0;

    for (int r = 0; r < h; r++) {
      for (int c = 0; c < w; c++) {
        if (!bloqueado[r][c]) totalLivres++;
      }
    }
    if (totalLivres <= 1) return true;

    final pintado = List.generate(h, (_) => List.filled(w, false));
    pintado[sr][sc] = true;

    const dirs = [
      (-1, 0),
      (1, 0),
      (0, -1),
      (0, 1),
    ];

    final visitadosEstado = <String>{};
    int passosBusca = 0;

    bool dfs(int r, int c, int pintadasAtual) {
      if (pintadasAtual == totalLivres) return true;
      passosBusca++;
      if (passosBusca > 8000) return false;

      final chave = '$r,$c,$pintadasAtual';
      if (visitadosEstado.contains(chave)) return false;
      visitadosEstado.add(chave);

      for (final (dr, dc) in dirs) {
        int nr = r;
        int nc = c;
        final marcadasAgora = <(int, int)>[];

        while (true) {
          final nextR = nr + dr;
          final nextC = nc + dc;
          if (nextR < 0 || nextC < 0 || nextR >= h || nextC >= w) break;
          if (bloqueado[nextR][nextC]) break;
          nr = nextR;
          nc = nextC;
          if (!pintado[nr][nc]) {
            pintado[nr][nc] = true;
            marcadasAgora.add((nr, nc));
          }
        }

        if (nr != r || nc != c) {
          if (dfs(nr, nc, pintadasAtual + marcadasAgora.length)) {
            return true;
          }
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
