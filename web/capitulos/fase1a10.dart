import 'dart:collection';
import 'dart:math';

enum TipoObstaculo { porta, janela }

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
  static const int linhas = 14;
  static const int colunas = 10;

  static FaseGerada gerar({required int numeroFase, required int capitulo}) {
    final faseClamp = numeroFase.clamp(1, 10);

    for (int tentativa = 0; tentativa < 150; tentativa++) {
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

      // Porta na base da parede (últimas 3 linhas)
      const portaH = 3;
      const portaW = 2;
      final portaCol = rng.nextInt(colunas - portaW + 1);
      const portaRow = linhas - portaH;
      marcar(portaRow, portaCol, portaH, portaW);
      obstaculos.add(
        const ObstaculoGrade(
          tipo: TipoObstaculo.porta,
          linha: portaRow,
          coluna: 0,
          largura: portaW,
          altura: portaH,
        ).copyWithColuna(portaCol),
      );

      // 1 a 3 janelas na parte superior/média
      final qtdJanelas = faseClamp <= 3 ? 1 : (faseClamp <= 7 ? 2 : 3);
      int colocadas = 0;
      int guard = 0;
      while (colocadas < qtdJanelas && guard < 60) {
        guard++;
        const janH = 2;
        const janW = 2;
        final janRow = rng.nextInt((linhas - portaH - janH).clamp(1, linhas - janH));
        final janCol = rng.nextInt(colunas - janW + 1);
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
          colocadas++;
        }
      }

      // Ponto inicial livre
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

      if (_todasCelulasAlcCallable(bloqueado, startR, startC)) {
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

    // Fallback garantido sem obstáculos extras
    return const FaseGerada(
      numeroFase: 1,
      capitulo: 1,
      linhas: linhas,
      colunas: colunas,
      inicioLinha: 0,
      inicioColuna: 0,
      obstaculos: [
        ObstaculoGrade(tipo: TipoObstaculo.porta, linha: linhas - 3, coluna: 4, largura: 2, altura: 3),
      ],
    );
  }

  static bool _todasCelulasAlcCallable(List<List<bool>> bloqueado, int sr, int sc) {
    int totalLivres = 0;
    for (final row in bloqueado) {
      for (final cell in row) {
        if (!cell) totalLivres++;
      }
    }

    final visitado = List.generate(bloqueado.length, (_) => List.filled(bloqueado[0].length, false));
    final fila = Queue<(int, int)>();
    visitado[sr][sc] = true;
    fila.add((sr, sc));
    int alcancados = 1;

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
        while (true) {
          final nextR = nr + dr;
          final nextC = nc + dc;
          if (nextR < 0 || nextC < 0 || nextR >= bloqueado.length || nextC >= bloqueado[0].length) {
            break;
          }
          if (bloqueado[nextR][nextC]) break;
          nr = nextR;
          nc = nextC;
          if (!visitado[nr][nc]) {
            visitado[nr][nc] = true;
            alcancados++;
            fila.add((nr, nc));
          }
        }
      }
    }

    return alcancados == totalLivres;
  }
}

extension on ObstaculoGrade {
  ObstaculoGrade copyWithColuna(int novaColuna) {
    return ObstaculoGrade(
      tipo: tipo,
      linha: linha,
      coluna: novaColuna,
      largura: largura,
      altura: altura,
    );
  }
}