import 'package:flutter/material.dart';
import 'avisos.dart';

class AdsServico {
  static Future<bool> exibirVideoRecompensado({
    required BuildContext context,
    required bool isAr,
    required bool Function() estaMontado,
  }) async {
    Avisos.mostrar(context, Avisos.exibindoVideo);
    await Future.delayed(const Duration(seconds: 2));
    if (!estaMontado() || !context.mounted) return false;
    Avisos.mostrar(context, isAr ? Avisos.arLiberado : Avisos.janelaLiberada);
    return true;
  }
}
