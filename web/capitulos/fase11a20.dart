import 'dart:collection';
import 'dart:math';
import 'fase1a10.dart';

enum TipoObstaculo11a20 { porta, janela, ralo }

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

    for (int tentativa = 0; tentativa < 180; tentativa++) {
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

      // 1) Porta na base da parede
      const portaH = 3;
      const portaW = 2;
      const portaRow = linhas - portaH;
      final portaCol = rng.nextInt(colunas - portaW + 1);
      marcar(portaRow, portaCol, portaH, portaW);
      obstaculos.add(
        ObstaculoFase11a20(
          tipo: TipoObstaculo11a20.porta,
          linha: portaRow,
          coluna: portaCol,
          largura: portaW,
          altura: portaH,
        ),
      );

      // 2) Ralo no cantinho inferior (última linha, esquerda ou direita)
      const raloH = 1;
      const raloW = 2;
      const raloRow = linhas - raloH;
      final raloCol = rng.nextBool() ? 0 : (colunas - raloW);
      if (podeColocar(raloRow, raloCol, raloH, raloW)) {
        marcar(raloRow, raloCol, raloH, raloW);
        obstaculos.add(
          ObstaculoFase11a20(
            tipo: TipoObstaculo11a20.ralo,
            linha: raloRow,
            coluna: raloCol,
            largura: raloW,
            altura: raloH,
          ),
        );
      }

      // 3) 2 a 3 janelas acima da base
      final qtdJanelas = faseClamp <= 15 ? 2 : 3;
      int colocadas = 0;
      int guard = 0;
      while (colocadas < qtdJanelas && guard < 70) {
        guard++;
        const janH = 2;
        const janW = 2;
        final janRow = rng.nextInt((linhas - portaH - janH).clamp(1, linhas - janH));
        final janCol = rng.nextInt(colunas - janW + 1);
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
          tipo: TipoObstaculo11a20.porta,
          linha: linhas - 3,
          coluna: 4,
          largura: 2,
          altura: 3,
        ),
        ObstaculoFase11a20(
          tipo: TipoObstaculo11a20.ralo,
          linha: linhas - 1,
          coluna: 0,
          largura: 2,
          altura: 1,
        ),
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