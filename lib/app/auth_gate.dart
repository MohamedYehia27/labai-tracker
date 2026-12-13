import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../data/catalog_seed.dart';
import '../data/seed_data.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../screens/home_shell.dart';
import '../screens/profile_setup_screen.dart';
import '../widgets/messages.dart';
import 'services.dart';

/// Signs in, seeds demo data on first run, then routes to the profile form
/// or to the main app.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<String> _bootstrap;

  @override
  void initState() {
    super.initState();
    _bootstrap = _start();
  }

  Future<String> _start() async {
    final uid = await Services.auth.ensureSignedIn();
    await seedDemoItemsIfEmpty(FirebaseFirestore.instance);
    try {
      await seedCatalogIfEmpty(FirebaseFirestore.instance);
    } catch (_) {
      // Seeding is debug-only; the catalog screens show their own error state.
    }
    return uid;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _bootstrap,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: EmptyState(
              icon: Icons.cloud_off_outlined,
              message: friendlyError(context, snapshot.error!),
              actionLabel: context.l10n.tryAgain,
              onAction: () => setState(() => _bootstrap = _start()),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final uid = snapshot.data!;
        return StreamBuilder<AppUser?>(
          stream: Services.auth.watchProfile(uid),
          builder: (context, profile) {
            if (profile.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final user = profile.data;
            if (user == null) return ProfileSetupScreen(uid: uid);
            // Keep the profile's language in step with the device choice.
            Services.locale.attachProfile(
                (code) => Services.auth.saveLanguage(uid, code));
            if (user.language != Services.locale.code) {
              WidgetsBinding.instance.addPostFrameCallback(
                  (_) => Services.locale.syncRemote());
            }
            return HomeShell(user: user);
          },
        );
      },
    );
  }
}
