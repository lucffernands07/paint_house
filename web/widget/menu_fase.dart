class TelaSelecaoFases extends StatelessWidget {
  final int totalFases;
  final int faseAtual;
  final int maiorFaseLiberada;
  final Map<int, int> estrelasPorFase;
  final ValueChanged<int> onSelecionarFase;
  final VoidCallback onFechar;

  const TelaSelecaoFases({
    super.key,
    this.totalFases = 28,
    required this.faseAtual,
    required this.maiorFaseLiberada,
    required this.estrelasPorFase,
    required this.onSelecionarFase,
    required this.onFechar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFAF6F0).withValues(alpha: 0.98),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Text(
                    'Fases',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF4A2E2B)),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: onFechar,
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Color(0x18000000), blurRadius: 6)],
                        ),
                        child: const Icon(Icons.close, color: Color(0xFF4B5563)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.92,
                ),
                itemCount: totalFases,
                itemBuilder: (ctx, idx) {
                  final numero = idx + 1;
                  final liberada = numero <= maiorFaseLiberada;
                  final estrelas = estrelasPorFase[numero] ?? 0;
                  final ehAtual = numero == faseAtual;

                  final corFundo = !liberada
                      ? const Color(0xFFE5E7EB)
                      : ehAtual
                          ? const Color(0xFFEF4444)
                          : estrelas > 0
                              ? Colors.white
                              : const Color(0xFFF3EFEA);
                  final corTexto = !liberada
                      ? const Color(0xFF9CA3AF)
                      : ehAtual
                          ? Colors.white
                          : estrelas > 0
                              ? const Color(0xFF3F2E26)
                              : const Color(0xFF8C7A70);

                  return InkWell(
                    onTap: liberada ? () => onSelecionarFase(numero) : null,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: corFundo,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: ehAtual ? const Color(0xFFB91C1C) : const Color(0x1A000000),
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$numero',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: corTexto),
                          ),
                          const SizedBox(height: 4),
                          if (!liberada)
                            const Icon(Icons.lock_rounded, size: 17, color: Color(0xFF9CA3AF))
                          else if (estrelas > 0)
                            _estrelasRow(estrelas, tamanho: 15, espaco: 1)
                          else
                            const SizedBox(height: 17),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
