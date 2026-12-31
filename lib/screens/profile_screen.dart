import 'package:flutter/material.dart';

import '../app/app_info.dart';
import '../app/services.dart';
import '../l10n/l10n.dart';
import 'chat_screen.dart';
import 'favorites_screen.dart';
import '../models/app_user.dart';
import '../models/reservation.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_chip.dart';
import 'language_picker_screen.dart';

/// Profile: name, then the student number and loan totals of a student, or
/// the role of staff and admins (they do not borrow).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final AppUser user;

  String get _initials {
    final parts =
        user.fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  /// Signs out and returns to the language picker (a new anonymous user is
  /// created at the next start).
  Future<void> _logout(BuildContext context) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.logoutTitle),
        content: Text(l.logoutBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.logoutAction)),
        ],
      ),
    );
    if (ok != true) return;
    await Services.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: 130),
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.paddingOf(context).top + 24, 20, 28),
          decoration: const BoxDecoration(
            color: AppColors.teal,
            borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(AppTheme.headerRadius)),
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: AppColors.sand, shape: BoxShape.circle),
                child: Text(_initials,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.fullName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                        user.isAdmin
                            ? context.l10n.roleAdmin
                            : user.isStaff
                                ? context.l10n.roleStaff
                                : context.l10n.studentNo(user.studentNo),
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: StreamBuilder<List<Reservation>>(
            stream: user.isStaff
                ? null
                : Services.reservations.watchMine(user.uid),
            builder: (context, snapshot) {
              final loans = snapshot.data ?? const <Reservation>[];
              final active = loans.where((l) => l.isActive).length;
              final returned =
                  loans.where((l) => l.returnedAt != null).length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!user.isStaff) ...[
                  Text(context.l10n.yourActivity,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: StatChip(
                              value: '$active',
                              label: context.l10n.moreActivity,
                              onDark: false)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: StatChip(
                              value: '$returned',
                              label: context.l10n.returnedStat,
                              onDark: false)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ],
                  if (!user.isStaff) ...[
                    Card(
                      child: InkWell(
                        key: const Key('profile-chat'),
                        borderRadius:
                            BorderRadius.circular(AppTheme.cardRadius),
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                    user: user, studentUid: user.uid))),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.chat_bubble_outline_rounded,
                                  color: AppColors.onTint),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(context.l10n.chatWithStaff,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                              ),
                              ValueListenableBuilder<int>(
                                valueListenable: Services.chatNotifier.unread,
                                builder: (context, n, _) => n > 0
                                    ? Badge(label: Text('$n'))
                                    : const SizedBox.shrink(),
                              ),
                              const Icon(Icons.chevron_right_rounded,
                                  color: AppColors.muted),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: InkWell(
                        key: const Key('profile-favorites'),
                        borderRadius:
                            BorderRadius.circular(AppTheme.cardRadius),
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => FavoritesScreen(user: user))),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.favorite_border_rounded,
                                  color: AppColors.onTint),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(context.l10n.favoritesTitle,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                              ),
                              const Icon(Icons.chevron_right_rounded,
                                  color: AppColors.muted),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                      onTap: () => showLanguageSheet(context),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.language,
                                color: AppColors.onTint),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(context.l10n.languageRow,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                            ),
                            Text(
                                AppLanguage.all
                                    .firstWhere(
                                        (l) => l.code == context.lang)
                                    .nativeName,
                                style: const TextStyle(
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right_rounded,
                                color: AppColors.muted),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                      onTap: () => _logout(context),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.logout_rounded,
                                color: AppColors.unavailable),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(context.l10n.logoutAction,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.unavailable)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              color: AppColors.onTint),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              context.l10n.aboutApp(appName),
                              style: const TextStyle(
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
