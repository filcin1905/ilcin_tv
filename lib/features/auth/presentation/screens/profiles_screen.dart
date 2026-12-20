// profiles_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilcin_tv/core/utils/device_service.dart';
import '../../data/models/profile_model.dart';
import '../controllers/auth_controller.dart';
import '../dialogs/delete_profile_dialog.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_header.dart';

class ProfilesScreen extends ConsumerStatefulWidget {
  const ProfilesScreen({super.key});

  @override
  ConsumerState<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends ConsumerState<ProfilesScreen> {
  bool _isEditMode = false;

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<ProfileModel>>>(profilesStreamProvider, (previous, next) {
      next.whenData((profiles) {
        if (profiles.isEmpty) {
          context.go('/add-profile');
        }
      });
    });

    final profilesAsync = ref.watch(profilesStreamProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final profiles = ref.read(profilesStreamProvider).value ?? [];
        
        if (profiles.isEmpty) {
          context.go('/add-profile');
        } else {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0F14),
        body: FocusTraversalGroup(
          policy: WidgetOrderTraversalPolicy(),
          child: SafeArea(
            left: false,
            child: Column(
              children: [
                ProfileHeader(
                  isEditMode: _isEditMode,
                  onToggleEditMode: _toggleEditMode,
                ),
                const SizedBox(height: 10),
                const Text(
                  "KİM İZLİYOR?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 24), // Boşluk biraz dengelendi
                Expanded(
                  child: profilesAsync.when(
                    data: (profiles) {
                      return Align(
                        // Kartların çok aşağıda durması engellendi, hafif yukarı (optik merkeze) konumlandırıldı
                        alignment: const Alignment(0, -0.3),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ...profiles.asMap().entries.map((entry) {
                                final index = entry.key;
                                final profile = entry.value;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 30),
                                  child: ProfileCard(
                                    title: profile.name,
                                    icon: Icons.person_rounded,
                                    backgroundColor: profile.isActivated
                                        ? const Color(0xFF4285F4)
                                        : Colors.grey.shade800,
                                    isEditMode: _isEditMode,
                                    autoFocusEdit: DeviceService.isTV && index == 0,
                                    onTap: () {
                                      if (!_isEditMode) {
                                        ref
                                            .read(authControllerProvider.notifier)
                                            .activateProfile(profile.id);
                                        context.go('/home');
                                      }
                                    },
                                    onEditTap: () => context.push('/add-profile', extra: profile),
                                    onDeleteTap: () => _showDeleteDialog(profile),
                                  ),
                                );
                              }),
                              Opacity(
                                opacity: _isEditMode ? 0.3 : 1.0,
                                child: ProfileCard(
                                  title: "PROFİL EKLE",
                                  icon: Icons.add_rounded,
                                  backgroundColor: const Color(0xFF1E1E1E),
                                  isBordered: true,
                                  isEditMode: false,
                                  enabled: !_isEditMode,
                                  onTap: () {
                                    if (!_isEditMode) {
                                      context.push('/add-profile');
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
                    ),
                    error: (err, stack) => Center(
                      child: Text('Hata oluştu: $err', style: const TextStyle(color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(ProfileModel profile) {
    showDialog(
      context: context,
      builder: (ctx) => DeleteProfileDialog(
        profileTitle: profile.name,
        onDelete: () {
          ref.read(authControllerProvider.notifier).deleteProfile(profile.id);
        },
      ),
    );
  }
}