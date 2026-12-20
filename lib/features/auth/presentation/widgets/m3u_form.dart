// lib/features/auth/widgets/m3u_form.dart

import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class M3UForm extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController urlController;
  final VoidCallback onSubmit;

  const M3UForm({
    super.key,
    required this.nameController,
    required this.urlController,
    required this.onSubmit,
  });

  @override
  State<M3UForm> createState() => _M3UFormState();
}

class _M3UFormState extends State<M3UForm> {
  late final FocusNode _nameFocusNode;
  late final FocusNode _urlFocusNode;

  @override
  void initState() {
    super.initState();
    _nameFocusNode = FocusNode();
    _urlFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  Widget _buildDarkInputField(
    String hint,
    IconData icon, {
    required TextEditingController controller,
    required FocusNode focusNode,
    required FocusNode? nextFocusNode,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF1D212C),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textInputAction: textInputAction,
        onSubmitted: (_) {
          if (nextFocusNode != null) {
            FocusScope.of(context).requestFocus(nextFocusNode);
          } else {
            widget.onSubmit();
          }
        },
        style: const TextStyle(color: Colors.white, fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
          prefixIcon: Icon(
            icon,
            color: Colors.white60,
            size: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF2C3141), width: 1.2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF2C3141), width: 1.2),
          ),
          // TV kumandasıyla odaklanıldığında belirginleşen mavi çerçeve
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2.2),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        ),
      ),
    );
  }

  Widget _buildSubmitPillButton(String text, {required VoidCallback onTap}) {
    // Sadece eylem butonlarında AppFocusBorder güvenle kullanılır
    return AppFocusBorder(
      borderRadius: 22,
      activeColor: Colors.blueAccent,
      enableScale: true, // TV'de odaklanınca hafif büyüme efekti
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF3B82F6),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildDarkInputField(
          'Profil Adı',
          Icons.edit_outlined,
          controller: widget.nameController,
          focusNode: _nameFocusNode,
          nextFocusNode: _urlFocusNode,
        ),
        const SizedBox(height: 12),
        _buildDarkInputField(
          'M3U URL Linki',
          Icons.link_rounded,
          controller: widget.urlController,
          focusNode: _urlFocusNode,
          nextFocusNode: null,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 18),
        _buildSubmitPillButton('SİSTEME GİRİŞ YAP', onTap: widget.onSubmit),
      ],
    );
  }
}