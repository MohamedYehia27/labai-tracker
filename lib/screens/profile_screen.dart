import 'package:flutter/material.dart';

import '../app/services.dart';
import '../models/app_user.dart';
import '../models/loan.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_chip.dart';

/// Student profile: name, student number and loan totals.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final AppUser user;

  String get _initials {
    final parts =
        user.fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 130),
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.paddingOf(context).top + 24, 20, 28),
          decoration: const BoxDecoration(
            color: AppColors.violet,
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
                    color: AppColors.lime, shape: BoxShape.circle),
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
                    Text('Student no. ${user.studentNo}',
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
          child: StreamBuilder<List<Loan>>(
            stream: Services.loans.watchMyLoans(user.uid),
            builder: (context, snapshot) {
              final loans = snapshot.data ?? const <Loan>[];
              final active = loans.where((l) => l.isActive).length;
              final returned =
                  loans.where((l) => l.returnedAt != null).length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your activity',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: StatChip(
                              value: '$active',
                              label: 'Active loans',
                              onDark: false)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: StatChip(
                              value: '$returned',
                              label: 'Returned',
                              onDark: false)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              color: AppColors.violetOnTint),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'LabAI Tracker · Kinneret Academic College. '
                              'Borrow with a QR scan, return with a photo check.',
                              style: TextStyle(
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
