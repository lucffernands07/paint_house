import 'package:flutter/material.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  bool somAtivado = true;
  bool vibracaoAtivada = true;
  double velocidadePincel = 1.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6C945),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Configurações',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Efeitos sonoros'),
              value: somAtivado,
              onChanged: (v) => setState(() => somAtivado = v),
            ),
            SwitchListTile(
              title: const Text('Vibração (Android)'),
              value: vibracaoAtivada,
              onChanged: (v) => setState(() => vibracaoAtivada = v),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Velocidade do pincel', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${velocidadePincel.toStringAsFixed(1)}x'),
              ],
            ),
            Slider(
              min: 0.5,
              max: 2.0,
              divisions: 6,
              value: velocidadePincel,
              onChanged: (v) => setState(() => velocidadePincel = v),
            ),
          ],
        ),
      ),
    );
  }
}