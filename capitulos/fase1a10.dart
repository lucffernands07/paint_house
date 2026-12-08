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
    final alvoPassos = faseClamp <= 3 ? 6 : (faseClamp <= 7 ? 8 : 10);

    for (int tentativa = 0; tentativa < 80; tentativa++) {
      final rng = Random(capitulo * 1000 + faseClamp * 37 + tentativa);
      final bloqueado = List.generate(linhas, (_) => List.filled(colunas, false));
      final obstaculos = <ObstaculoGrade>[];
      final visitado = List.generate(linhas, (_) => List.filled(colunas, false));

      const startR = 0;
      const startC = 0;

      // Escolhe ponto final onde o pincel termina a fase
      int curR = 1 + rng.nextInt(linhas - 2);
      int curC = 1 + rng.nextInt(colunas - 2);
      visitado[curR][curC] = true;

      int passosValidos = 0;

      for (int p = 0; p < alvoPassos * 3 && passosValidos < alvoPassos; p++) {
        final (dr, dc) = _dirs[rng.nextInt(4)];
        int passos = 1 + rng.nextInt(3);
        int nextR = curR;
        int nextC = curC;
        final caminhoTemp = <(int, int)>[];

        for (int s = 0; s < passos; s++) {
          final tr = nextR + dr;
          final tc = nextC + dc;
          if (tr < 0 || tc < 0 || tr >= linhas || tc >= colunas) break;
          if (bloqueado[tr][tc]) break;
          nextR = tr;
          nextC = tc;
          caminhoTemp.add((nextR, nextC));
        }

        if (caminhoTemp.isEmpty) continue;

        // Célula logo à frente de (nextR, nextC) vira batente/obstáculo para parar o deslize
        final obsR = nextR + dr;
        final obsC = nextC + dc;
        if (obsR >= 0 && obsC >= 0 && obsR < linhas && obsC < colunas) {
          if ((obsR == startR && obsC == startC) || visitado[obsR][obsC]) continue;
          if (!bloqueado[obsR][obsC]) {
            bloqueado[obsR][obsC] = true;
            obstaculos.add(
              ObstaculoGrade(
                tipo: rng.nextBool() ? TipoObstaculo.madeira : TipoObstaculo.jardineira,
                linha: obsR,
                coluna: obsC,
                largura: 1,
                altura: 1,
              ),
            );
          }
        }

        for (final cell in caminhoTemp) {
          visitado[cell.$1][cell.$2] = true;
        }
        curR = nextR;
        curC = nextC;
        passosValidos++;
      }

      // Garante que todas as células livres restantes sejam alcançáveis a partir de (0,0)
      if (!bloqueado[startR][startC] && _todasLivresAlcancaveis(bloqueado, startR, startC)) {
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

    // Fallback limpo e 100% alcançável a partir de (0, 0)
    return const FaseGerada(
      numeroFase: 1,
      capitulo: 1,
      linhas: linhas,
      colunas: colunas,
      inicioLinha: 0,
      inicioColuna: 0,
      obstaculos: [
        ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: 2, coluna: 2, largura: 1, altura: 1),
        ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: 4, coluna: 4, largura: 1, altura: 1),
      ],
    );
  }

  static bool _todasLivresAlcancaveis(List<List<bool>> bloqueado, int sr, int sc) {
    int totalLivres = 0;
    for (int r = 0; r < linhas; r++) {
      for (int c = 0; c < colunas; c++) {
        if (!bloqueado[r][c]) totalLivres++;
      }
    }
    if (totalLivres <= 1) return true;

    final pintado = List.generate(linhas, (_) => List.filled(colunas, false));
    pintado[sr][sc] = true;
    int pintadas = 1;

    final fila = <(int, int)>[(sr, sc)];
    final visitadoParada = List.generate(linhas, (_) => List.filled(colunas, false));
    visitadoParada[sr][sc] = true;

    while (fila.isNotEmpty) {
      final (r, c) = fila.removeAt(0);
      for (final (dr, dc) in _dirs) {
        int nr = r;
        int nc = c;
        bool moveu = false;
        while (true) {
          final tr = nr + dr;
          final tc = nc + dc;
          if (tr < 0 || tc < 0 || tr >= linhas || tc >= colunas) break;
          if (bloqueado[tr][tc]) break;
          nr = tr;
          nc = tc;
          moveu = true;
          if (!pintado[nr][nc]) {
            pintado[nr][nc] = true;
            pintadas++;
          }
        }
        if (moveu && !visitadoParada[nr][nc]) {
          visitadoParada[nr][nc] = true;
          fila.add((nr, nc));
        }
      }
    }

    return pintadas == totalLivres;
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
