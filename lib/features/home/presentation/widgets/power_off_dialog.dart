import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PowerOffDialog extends StatelessWidget {
  const PowerOffDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const PowerOffDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF161922),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Colors.white10),
      ),
      title: const Row(
        children: [
          Icon(Icons.power_settings_new_rounded, color: Colors.redAccent, size: 22),
          SizedBox(width: 10),
          Text(
            "Uygulamadan Çıkış",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      content: const Text(
        "İlçin TV uygulamasını kapatmak istediğinize emin misiniz?",
        style: TextStyle(color: Colors.white70, fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Vazgeç", style: TextStyle(color: Colors.white54)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            Navigator.of(context).pop();
            SystemNavigator.pop();
          },
          child: const Text("Evet, Kapat"),
        ),
      ],
    );
  }
}