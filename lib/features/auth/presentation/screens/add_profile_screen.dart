// add_profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import '../../data/models/profile_model.dart';
import '../controllers/auth_controller.dart';
import '../../../home/controllers/sync_controller.dart';
import '../widgets/add_profile_sidebar.dart';
import '../widgets/xtream_form.dart';
import '../widgets/m3u_form.dart';

class AddProfileScreen extends ConsumerStatefulWidget {
  final ProfileModel? profile;

  const AddProfileScreen({super.key, this.profile});

  @override
  ConsumerState<AddProfileScreen> createState() => _AddProfileScreenState();
}

class _AddProfileScreenState extends ConsumerState<AddProfileScreen> {
  int _selectedTabIndex = 0; // 0: Xtream, 1: M3U
  bool _isLoading = false;

  late final TextEditingController _xtreamNameController;
  late final TextEditingController _xtreamUrlController;
  late final TextEditingController _xtreamUserController;
  late final TextEditingController _xtreamPassController;

  late final TextEditingController _m3uNameController;
  late final TextEditingController _m3uUrlController;

  bool get isEditing => widget.profile != null;

  @override
  void initState() {
    super.initState();
    _xtreamNameController = TextEditingController(text: widget.profile?.name ?? '');
    _xtreamUrlController = TextEditingController(text: widget.profile?.url ?? '');
    _xtreamUserController = TextEditingController(text: widget.profile?.username ?? '');
    _xtreamPassController = TextEditingController(text: widget.profile?.password ?? '');

    _m3uNameController = TextEditingController();
    _m3uUrlController = TextEditingController();
  }

  @override
  void dispose() {
    _xtreamNameController.dispose();
    _xtreamUrlController.dispose();
    _xtreamUserController.dispose();
    _xtreamPassController.dispose();
    _m3uNameController.dispose();
    _m3uUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleXtreamSubmit() async {
    if (_isLoading) return;

    final name = _xtreamNameController.text.trim();
    final url = _xtreamUrlController.text.trim();
    final user = _xtreamUserController.text.trim();
    final pass = _xtreamPassController.text.trim();

    if (name.isEmpty || url.isEmpty || user.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen tüm alanları doldurun.'),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authNotifier = ref.read(authControllerProvider.notifier);
    bool success = false;

    try {
      if (isEditing) {
        success = await authNotifier.updateXtreamProfile(
          profile: widget.profile!,
          newName: name,
          newServerUrl: url,
          newUsername: user,
          newPassword: pass,
        );
      } else {
        success = await authNotifier.loginAndSaveXtream(
          profileName: name,
          serverUrl: url,
          username: user,
          password: pass,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }

    if (!mounted) return;

    if (success) {
      if (isEditing) {
        context.pop();
      } else {
        context.go('/home');
        Future.microtask(() {
          ref.read(syncControllerProvider.notifier).syncActiveProfile();
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Güncelleme başarısız! Bilgileri kontrol edin.'
                : 'Bağlantı başarısız! Bilgileri kontrol edin.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _handleM3uSubmit() async {
    if (_isLoading) return;

    final name = _m3uNameController.text.trim();
    final url = _m3uUrlController.text.trim();

    if (name.isEmpty || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen profil adı ve M3U URL adresini doldurun.'),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authNotifier = ref.read(authControllerProvider.notifier);
    bool success = false;

    try {
      // M3U giriş ve kaydetme metodunu buraya bağlayabilirsin
      success = await authNotifier.loginAndSaveM3u(
        profileName: name,
        m3uUrl: url,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }

    if (!mounted) return;

    if (success) {
      context.go('/home');
      Future.microtask(() {
        ref.read(syncControllerProvider.notifier).syncActiveProfile();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('M3U bağlantısı başarısız! Linki kontrol edin.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF14161D),
      body: Row(
        children: [
          // Sol Panel (Geri Tuşu, Başlık, Tam Ortalanmış Logo)
          AddProfileSidebar(
            isEditing: isEditing,
            isKeyboardOpen: keyboardHeight > 0,
          ),

          Container(width: 1, color: const Color(0xFF262A36)),

          // Sağ Panel
          Expanded(
            child: Container(
              color: const Color(0xFF14161D),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // SEKME ALANI: Burada sabit durur, kesinlikle aşağı inmez veya kaymaz.
                      if (!isEditing) ...[
                        Row(
                          children: [
                          
                            Expanded(
                              child: _buildTabButton(
                                title: 'XSTREAM',
                                icon: Icons.cloud_outlined,
                                index: 0,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTabButton(
                                title: 'M3U URL',
                                icon: Icons.link_rounded,
                                index: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],

                      // FORM ALANI: Dikeyde ortalanır, sadece içerik fazla gelirse veya klavye açılırsa kaydırılır.
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              padding: EdgeInsets.only(
                                bottom: keyboardHeight > 0 ? keyboardHeight + 20 : 0,
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: Center(
                                  child: FocusTraversalGroup(
                                    policy: OrderedTraversalPolicy(),
                                    child: _selectedTabIndex == 0
                                        ? XtreamForm(
                                            nameController: _xtreamNameController,
                                            urlController: _xtreamUrlController,
                                            userController: _xtreamUserController,
                                            passController: _xtreamPassController,
                                            isEditing: isEditing,
                                            isLoading: _isLoading,
                                            onSubmit: _handleXtreamSubmit,
                                          )
                                        : M3UForm(
                                          nameController: _m3uNameController,
                                          urlController: _m3uUrlController,
                                          onSubmit: _handleM3uSubmit, // <-- Bağlantı sağlandı
                                        ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required IconData icon,
    required int index,
  }) {
    final isSelected = _selectedTabIndex == index;

    return AppFocusBorder(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _selectedTabIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFF1D212C),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF60A5FA) : const Color(0xFF2C3141),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white60,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}