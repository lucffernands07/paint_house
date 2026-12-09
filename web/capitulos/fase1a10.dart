import 'dart:math';

enum TipoObstaculo {
  porta,
  janela,
  madeira,
  jardineira,
  ralo,
  arCondicionado,
  janelaDupla,
}

enum DirecaoAr {
  esquerda,
  direita,
  ambos,
}

class ObstaculoGrade {
  final TipoObstaculo tipo;
  final int linha;
  final int coluna;
  final int largura;
  final int altura;
  final int variacaoCor; // 0 = marrom, 1 = cinza (para porta)
  final DirecaoAr direcaoAr;

  const ObstaculoGrade({
    required this.tipo,
    required this.linha,
    required this.coluna,
    required this.largura,
    required this.altura,
    this.variacaoCor = 0,
    this.direcaoAr = DirecaoAr.ambos,
  });

  ObstaculoGrade copyWith({
    TipoObstaculo? tipo,
    int? linha,
    int? coluna,
    int? largura,
    int? altura,
    int? variacaoCor,
    DirecaoAr? direcaoAr,
  }) {
    return ObstaculoGrade(
      tipo: tipo ?? this.tipo,
      linha: linha ?? this.linha,
      coluna: coluna ?? this.coluna,
      largura: largura ?? this.largura,
      altura: altura ?? this.altura,
      variacaoCor: variacaoCor ?? this.variacaoCor,
      direcaoAr: direcaoAr ?? this.direcaoAr,
    );
  }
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

  static DirecaoAr _direcaoPorFase(int faseClamp) {
    if (faseClamp % 3 == 1) return DirecaoAr.direita;
    if (faseClamp % 3 == 2) return DirecaoAr.esquerda;
    return DirecaoAr.ambos;
  }

  static List<ObstaculoGrade> _layoutBase(int faseClamp, int corPorta) {
    final usarPortaNoCanto = faseClamp.isEven;
    final cantoEsquerdo = (faseClamp % 4) < 2;
    final colCanto = cantoEsquerdo ? 0 : colunas - 1;
    final direcaoAr = _direcaoPorFase(faseClamp);

    final cantoFixo = usarPortaNoCanto
        ? ObstaculoGrade(
            tipo: TipoObstaculo.porta,
            linha: linhas - 2,
            coluna: colCanto,
            largura: 1,
            altura: 2,
            variacaoCor: corPorta,
          )
        : ObstaculoGrade(
            tipo: TipoObstaculo.ralo,
            linha: linhas - 1,
            coluna: colCanto,
            largura: 1,
            altura: 1,
          );

    return [
      ObstaculoGrade(
        tipo: TipoObstaculo.arCondicionado,
        linha: 3,
        coluna: 2,
        largura: 2,
        altura: 1,
        direcaoAr: direcaoAr,
      ),
      ObstaculoGrade(tipo: TipoObstaculo.madeira, linha: 1, coluna: 0, largura: 2, altura: 1),
      ObstaculoGrade(tipo: TipoObstaculo.janela, linha: 2, coluna: 5, largura: 1, altura: 2),
      ObstaculoGrade(
        tipo: TipoObstaculo.jardineira,
        linha: 5,
        coluna: cantoEsquerdo ? 2 : 1,
        largura: 2,
        altura: 1,
      ),
      cantoFixo,
    ];
  }

  static FaseGerada gerar({required int numeroFase, required int capitulo}) {
    final faseClamp = numeroFase.clamp(1, 10);
    final rng = Random(capitulo * 1000 + faseClamp * 31);
    final corPorta = rng.nextInt(2); // 0 = marrom, 1 = cinza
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

    for (final obs in _layoutBase(faseClamp, corPorta)) {
      if (podeColocar(obs.linha, obs.coluna, obs.altura, obs.largura)) {
        marcar(obs.linha, obs.coluna, obs.altura, obs.largura);
        obstaculos.add(obs);
      }
    }

    const startR = 0;
    const startC = 0;
    if (!bloqueado[startR][startC] && _podeConcluir100(bloqueado, startR, startC)) {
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

    return FaseGerada(
      numeroFase: faseClamp,
      capitulo: capitulo,
      linhas: linhas,
      colunas: colunas,
      inicioLinha: 0,
      inicioColuna: 0,
      obstaculos: _layoutBase(1, corPorta),
    );
  }

  static List<List<int>> obterFase(int numeroFase, {int linhas = 7, int colunas = 6}) {
    final fase = gerar(numeroFase: numeroFase, capitulo: 1);
    final matriz = List.generate(linhas, (_) => List.filled(colunas, 0));

    for (final obs in fase.obstaculos) {
      final codigo = switch (obs.tipo) {
        TipoObstaculo.madeira => 1,
        TipoObstaculo.janela => 2,
        TipoObstaculo.jardineira => 3,
        TipoObstaculo.ralo => 4,
        TipoObstaculo.arCondicionado => switch (obs.direcaoAr) {
            DirecaoAr.esquerda => 51,
            DirecaoAr.direita => 52,
            DirecaoAr.ambos => 5,
          },
        TipoObstaculo.porta => obs.variacaoCor == 1 ? 61 : 60,
        TipoObstaculo.janelaDupla => 7,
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
      (1, 0),
      (0, 1),
      (-1, 0),
      (0, -1),
    ];

    final visitadosEstado = <String>{};
    int passos = 0;

    bool dfs(int r, int c, int pintadasAtual) {
      if (pintadasAtual == totalLivres) return true;
      passos++;
      if (passos > 4000) return false;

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
