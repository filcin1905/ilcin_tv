// lib/features/auth/widgets/xtream_form.dart

import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class XtreamForm extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController urlController;
  final TextEditingController userController;
  final TextEditingController passController;
  final bool isEditing;
  final bool isLoading;
  final VoidCallback onSubmit;

  const XtreamForm({
    super.key,
    required this.nameController,
    required this.urlController,
    required this.userController,
    required this.passController,
    required this.isEditing,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  State<XtreamForm> createState() => _XtreamFormState();
}

class _XtreamFormState extends State<XtreamForm> {
  // TV D-pad ve odak geçişleri için FocusNode tanımları
  late final FocusNode _nameFocusNode;
  late final FocusNode _urlFocusNode;
  late final FocusNode _userFocusNode;
  late final FocusNode _passFocusNode;

  @override
  void initState() {
    super.initState();
    _nameFocusNode = FocusNode();
    _urlFocusNode = FocusNode();
    _userFocusNode = FocusNode();
    _passFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _urlFocusNode.dispose();
    _userFocusNode.dispose();
    _passFocusNode.dispose();
    super.dispose();
  }

  Widget _buildDarkInputField(
    String hint,
    IconData icon, {
    required TextEditingController controller,
    required FocusNode focusNode,
    required FocusNode? nextFocusNode,
    TextInputAction textInputAction = TextInputAction.next,
    bool isPassword = false,
  }) {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: const Color(0xFF1D212C),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: isPassword,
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
          // TV Kumandasıyla odaklanıldığında beliren şık mavi kenarlık
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2.2),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        ),
      ),
    );
  }

  Widget _buildSubmitPillButton(String text, {required VoidCallback onTap}) {
    // Buton tıklanabilir bir eylem olduğu için AppFocusBorder güvenle kullanılabilir
    return AppFocusBorder(
      borderRadius: 22,
      activeColor: Colors.blueAccent,
      enableScale: true, // TV'de odaklanınca hafif büyüme efekti
      onTap: widget.isLoading ? null : onTap,
      child: Container(
        height: 45,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF3B82F6),
          borderRadius: BorderRadius.circular(22),
        ),
        child: widget.isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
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
          'Sunucu Adresi',
          Icons.dns_outlined,
          controller: widget.urlController,
          focusNode: _urlFocusNode,
          nextFocusNode: _userFocusNode,
        ),
        const SizedBox(height: 12),
        _buildDarkInputField(
          'Kullanıcı Adı',
          Icons.person_outline,
          controller: widget.userController,
          focusNode: _userFocusNode,
          nextFocusNode: _passFocusNode,
        ),
        const SizedBox(height: 12),
        _buildDarkInputField(
          'Şifre',
          Icons.lock_outline,
          controller: widget.passController,
          focusNode: _passFocusNode,
          nextFocusNode: null,
          textInputAction: TextInputAction.done,
          isPassword: true,
        ),
        const SizedBox(height: 18),
        _buildSubmitPillButton(
          widget.isEditing ? 'PROFİLİ GÜNCELLE' : 'SİSTEME GİRİŞ YAP',
          onTap: widget.onSubmit,
        ),
      ],
    );
  }
}