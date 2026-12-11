import 'package:flutter/material.dart';

class HeaderFase extends StatelessWidget {
  final int capitulo, fase, pintadas, total;
  final Color corTinta;
  final VoidCallback onVoltar, onReiniciar;

  const HeaderFase({
    super.key,
    required this.capitulo,
    required this.fase,
    required this.pintadas,
    required this.total,
    required this.corTinta,
    required this.onVoltar,
    required this.onReiniciar,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total <= 0 ? 0.0 : (pintadas / total).clamp(0.0, 1.0);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFFFAF6F0),
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1.5)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              IconButton(
                onPressed: onVoltar,
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF3F2E26)),
              ),
              Text(
                'Cap. $capitulo • Fase $fase',
                style: const TextStyle(
                  color: Color(0xFF3F2E26),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              IconButton(
                onPressed: onReiniciar,
                icon: const Icon(Icons.refresh_rounded, color: Color(0xFF3F2E26)),
              ),
            ]),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 8,
                backgroundColor: const Color(0xFFE5E7EB),
                valueColor: AlwaysStoppedAnimation<Color>(corTinta),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Pintado: ${(pct * 100).round()}%',
              style: const TextStyle(
                color: Color(0xFF78685E),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
