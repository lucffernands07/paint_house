import 'dart:collection';
import 'dart:math';
import 'fase1a10.dart';

enum TipoObstaculo11a20 { porta, janela, madeira, jardineira, ralo }

class ObstaculoFase11a20 {
  final TipoObstaculo11a20 tipo;
  final int linha;
  final int coluna;
  final int largura;
  final int altura;

  const ObstaculoFase11a20({
    required this.tipo,
    required this.linha,
    required this.coluna,
    required this.largura,
    required this.altura,
  });
}

class FaseGerada11a20 {
  final int numeroFase;
  final int capitulo;
  final int linhas;
  final int colunas;
  final int inicioLinha;
  final int inicioColuna;
  final List<ObstaculoFase11a20> obstaculos;

  const FaseGerada11a20({
    required this.numeroFase,
    required this.capitulo,
    required this.linhas,
    required this.colunas,
    required this.inicioLinha,
    required this.inicioColuna,
    required this.obstaculos,
  });
}

class GeradorFase11a20 {
  static const int linhas = GeradorFase1a10.linhas;
  static const int colunas = GeradorFase1a10.colunas;

  static FaseGerada11a20 gerar({required int numeroFase, required int capitulo}) {
    final faseClamp = numeroFase.clamp(11, 20);

    for (int tentativa = 0; tentativa < 220; tentativa++) {
      final rng = Random(capitulo * 2000 + faseClamp * 47 + tentativa);
      final bloqueado = List.generate(linhas, (_) => List.filled(colunas, false));
      final obstaculos = <ObstaculoFase11a20>[];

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

      // 1) Ralo na última linha
      const raloH = 1;
      const raloW = 1;
      const raloRow = linhas - raloH;
      final raloCol = rng.nextBool() ? 1 : (colunas - 2);
      if (podeColocar(raloRow, raloCol, raloH, raloW)) {
        marcar(raloRow, raloCol, raloH, raloW);
        obstaculos.add(
          const ObstaculoFase11a20(
            tipo: TipoObstaculo11a20.ralo,
            linha: raloRow,
            coluna: 0,
            largura: raloW,
            altura: raloH,
          ).copyWithColuna(raloCol),
        );
      }

      // 2) Janela vertical (2x1)
      const janH = 2;
      const janW = 1;
      final janRow = 1 + rng.nextInt(2);
      final janCol = 3 + rng.nextInt(2);
      if (podeColocar(janRow, janCol, janH, janW)) {
        marcar(janRow, janCol, janH, janW);
        obstaculos.add(
          ObstaculoFase11a20(
            tipo: TipoObstaculo11a20.janela,
            linha: janRow,
            coluna: janCol,
            largura: janW,
            altura: janH,
          ),
        );
      }

      // 3) Vigas de madeira e jardineira com grama
      final qtdObstaculos = faseClamp <= 15 ? 2 : 3;
      int colocadas = 0;
      int guard = 0;
      while (colocadas < qtdObstaculos && guard < 70) {
        guard++;
        final w = rng.nextBool() ? 3 : 2;
        final r = 1 + rng.nextInt(linhas - 2);
        final c = rng.nextInt((colunas - w + 1).clamp(1, colunas));
        if (podeColocar(r, c, 1, w)) {
          marcar(r, c, 1, w);
          final tipo = (colocadas == qtdObstaculos - 1 && r >= 3)
              ? TipoObstaculo11a20.jardineira
              : TipoObstaculo11a20.madeira;
          obstaculos.add(
            ObstaculoFase11a20(
              tipo: tipo,
              linha: r,
              coluna: c,
              largura: w,
              altura: 1,
            ),
          );
          colocadas++;
        }
      }

      int startR = 0;
      int startC = 0;
      bool achouInicio = false;
      for (int r = 0; r < linhas && !achouInicio; r++) {
        for (int c = 0; c < colunas && !achouInicio; c++) {
          if (!bloqueado[r][c]) {
            startR = r;
            startC = c;
            achouInicio = true;
          }
        }
      }
      if (!achouInicio) continue;

      if (_faseConcluivel(bloqueado, startR, startC)) {
        return FaseGerada11a20(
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

    return const FaseGerada11a20(
      numeroFase: 11,
      capitulo: 1,
      linhas: linhas,
      colunas: colunas,
      inicioLinha: 0,
      inicioColuna: 0,
      obstaculos: [
        ObstaculoFase11a20(
          tipo: TipoObstaculo11a20.ralo,
          linha: linhas - 1,
          coluna: 1,
          largura: 1,
          altura: 1,
        ),
        ObstaculoFase11a20(
          tipo: TipoObstaculo11a20.janela,
          linha: 1,
          coluna: 4,
          largura: 1,
          altura: 2,
        ),
        ObstaculoFase11a20(
          tipo: TipoObstaculo11a20.jardineira,
          linha: 4,
          coluna: 3,
          largura: 2,
          altura: 1,
        ),
      ],
    );
  }

  static List<List<int>> obterFase(int numeroFase, {int linhas = 7, int colunas = 6}) {
    final fase = gerar(numeroFase: numeroFase, capitulo: 1);
    final matriz = List.generate(linhas, (_) => List.filled(colunas, 0));

    for (final obs in fase.obstaculos) {
      final codigo = switch (obs.tipo) {
        TipoObstaculo11a20.madeira => 1,
        TipoObstaculo11a20.porta => 1,
        TipoObstaculo11a20.janela => 2,
        TipoObstaculo11a20.jardineira => 3,
        TipoObstaculo11a20.ralo => 4,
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

  static bool _faseConcluivel(List<List<bool>> bloqueado, int sr, int sc) {
    final h = bloqueado.length;
    final w = bloqueado[0].length;
    int totalLivres = 0;

    for (int r = 0; r < h; r++) {
      for (int c = 0; c < w; c++) {
        if (!bloqueado[r][c]) totalLivres++;
      }
    }
    if (totalLivres == 0) return false;

    final pintado = List.generate(h, (_) => List.filled(w, false));
    final visitadoParada = List.generate(h, (_) => List.filled(w, false));
    final fila = Queue<(int, int)>();

    pintado[sr][sc] = true;
    visitadoParada[sr][sc] = true;
    fila.add((sr, sc));
    int pintadasCont = 1;

    const dirs = [
      (-1, 0),
      (1, 0),
      (0, -1),
      (0, 1),
    ];

    while (fila.isNotEmpty) {
      final (r, c) = fila.removeFirst();

      for (final (dr, dc) in dirs) {
        int nr = r;
        int nc = c;
        bool moveu = false;

        while (true) {
          final nextR = nr + dr;
          final nextC = nc + dc;
          if (nextR < 0 || nextC < 0 || nextR >= h || nextC >= w) break;
          if (bloqueado[nextR][nextC]) break;

          nr = nextR;
          nc = nextC;
          moveu = true;

          if (!pintado[nr][nc]) {
            pintado[nr][nc] = true;
            pintadasCont++;
          }
        }

        if (moveu && !visitadoParada[nr][nc]) {
          visitadoParada[nr][nc] = true;
          fila.add((nr, nc));
        }
      }
    }

    return pintadasCont == totalLivres;
  }
}

extension on ObstaculoFase11a20 {
  ObstaculoFase11a20 copyWithColuna(int novaColuna) {
    return ObstaculoFase11a20(
      tipo: tipo,
      linha: linha,
      coluna: novaColuna,
      largura: largura,
      altura: altura,
    );
  }
}
