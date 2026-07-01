import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mad/controllers/account_controller.dart';
import 'package:mad/screen/order_history_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AccountController());

    return Obx(() {
      final name = controller.name.value;
      final email = controller.email.value;
      final provider = controller.provider.value;
      final uid = controller.uid.value;
      final photoUrl = controller.photoUrl.value;

      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'គណនី',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 28),
                Center(
                  child: Column(
                    children: [
                      _ProfileAvatar(photoUrl: photoUrl),
                      const SizedBox(height: 10),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFE84F5F),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(color: Color(0xFF777777)),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _AccountChip(
                            icon: Icons.verified_user_outlined,
                            label: 'Provider: $provider',
                          ),
                          if (uid.isNotEmpty)
                            _AccountChip(
                              icon: Icons.key_rounded,
                              label: uid.length > 12
                                  ? '${uid.substring(0, 12)}...'
                                  : uid,
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _ConnectionStatus(provider: provider),
                      if (provider.toLowerCase() == 'facebook') ...[
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: controller.refreshFacebookProfile,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Load Facebook profile photo'),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 34),
                const _ProfileAction(
                  icon: Icons.person_outline,
                  title: 'ព័ត៌មានផ្ទាល់ខ្លួន',
                ),
                _ProfileAction(
                  icon: Icons.receipt_long_outlined,
                  title: 'វិក្កយបត្រការបញ្ជាទិញ',
                  onTap: () {
                    Get.to(() => const OrderHistoryScreen());
                  },
                ),
                const _ProfileAction(icon: Icons.history, title: 'ប្រវត្តិអាន'),
                const _ProfileAction(
                  icon: Icons.download_done,
                  title: 'បានទាញយក',
                ),
                _ProfileAction(
                  icon: Icons.logout,
                  title: 'ចាកចេញ',
                  onTap: controller.logout,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.photoUrl});

  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      width: 104,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFEFF2FA),
        border: Border.all(color: const Color(0xFFE0E4EF), width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: photoUrl.isEmpty
          ? const Icon(
              Icons.account_circle,
              color: Color(0xFF888888),
              size: 100,
            )
          : Image.network(
              photoUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                }
                return const Center(
                  child: SizedBox(
                    height: 26,
                    width: 26,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.account_circle,
                  color: Color(0xFF888888),
                  size: 100,
                );
              },
            ),
    );
  }
}

class _ConnectionStatus extends StatelessWidget {
  const _ConnectionStatus({required this.provider});

  final String provider;

  @override
  Widget build(BuildContext context) {
    final isFacebook = provider.toLowerCase() == 'facebook';
    final color = isFacebook
        ? const Color(0xFF1877F2)
        : const Color(0xFF22A65A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isFacebook
                ? Icons.facebook_rounded
                : Icons.check_circle_outline_rounded,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            'Connected with $provider Authentication',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountChip extends StatelessWidget {
  const _AccountChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F7FB),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE8E9EF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFFE84F5F), size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({required this.icon, required this.title, this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEEEEEE)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFE84F5F)),
            const SizedBox(width: 14),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
            const Icon(Icons.chevron_right, color: Color(0xFFBBBBBB)),
          ],
        ),
      ),
    );
  }
}
