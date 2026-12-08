import 'dart:collection';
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

    for (int tentativa = 0; tentativa < 160; tentativa++) {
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

      // Janela vertical (1x2) na parte superior/média como na referência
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

      // Vigas horizontais de madeira e jardineira com grama (grade 7x6)
      final qtdMadeiras = faseClamp <= 3 ? 1 : (faseClamp <= 7 ? 2 : 3);
      int colocadas = 0;
      int guard = 0;
      while (colocadas < qtdMadeiras && guard < 60) {
        guard++;
        final w = faseClamp >= 5 && rng.nextBool() ? 3 : 2;
        final r = 1 + rng.nextInt(linhas - 2);
        final c = rng.nextInt((colunas - w + 1).clamp(1, colunas));
        if (podeColocar(r, c, 1, w)) {
          marcar(r, c, 1, w);
          final tipo = (colocadas == qtdMadeiras - 1 && r >= 3)
              ? TipoObstaculo.jardineira
              : TipoObstaculo.madeira;
          obstaculos.add(
            ObstaculoGrade(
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

    return const FaseGerada(
      numeroFase: 1,
      capitulo: 1,
      linhas: linhas,
      colunas: colunas,
      inicioLinha: 0,
      inicioColuna: 0,
      obstaculos: [
        ObstaculoGrade(tipo: TipoObstaculo.janela, linha: 1, coluna: 4, largura: 1, altura: 2),
        ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: 2, coluna: 0, largura: 3, altura: 1),
        ObstaculoGrade(tipo: TipoObstaculo.jardineira, linha: 4, coluna: 3, largura: 2, altura: 1),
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
