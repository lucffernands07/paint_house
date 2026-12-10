import 'package:flutter/material.dart';

class Avisos {
  static const String semEspaco = 'Sem espaço livre nessa posição.';
  static const String celulaOcupada = 'Escolha células livres sem o pincel.';
  static const String encostoInvalido = 'Só pode encostar em outro bônus.';
  static const String exibindoVideo = 'Exibindo vídeo recompensado...';
  static const String arLiberado = '+1 Ar-Condicionado liberado!';
  static const String janelaLiberada = '+1 Janela liberada!';

  static void mostrar(BuildContext context, String msg) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1F2937),
        behavior: SnackBarBehavior.floating,
        content: Row(children: [
          Expanded(child: Text(msg, style: const TextStyle(color: Colors.white))),
          const SizedBox(width: 8),
          InkWell(
            onTap: messenger.hideCurrentSnackBar,
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.close, color: Color(0xFFEF4444), size: 20),
            ),
          ),
        ]),
      ),
    );
  }
}
