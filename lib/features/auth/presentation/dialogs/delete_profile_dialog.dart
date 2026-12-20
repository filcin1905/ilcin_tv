import 'package:flutter/material.dart';

class DeleteProfileDialog extends StatelessWidget {
  final String profileTitle;
  final VoidCallback onDelete;

  const DeleteProfileDialog({
    super.key,
    required this.profileTitle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF161922),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Profili Sil', style: TextStyle(color: Colors.white)),
      content: Text(
        '"$profileTitle" profilini ve tüm sunucu bilgilerini silmek istediğinize emin misiniz?',
        style: const TextStyle(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal', style: TextStyle(color: Colors.white54)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () {
            onDelete();
            Navigator.pop(context);
          },
          child: const Text('Sil', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}