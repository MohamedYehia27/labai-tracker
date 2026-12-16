import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../screens/home_shell.dart';
import '../screens/profile_setup_screen.dart';
import '../widgets/messages.dart';
import 'services.dart';

/// Signs in anonymously, then routes to the profile form
/// or to the main app.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<String> _bootstrap;

  /// One profile stream per signed-in user (not a new one on every rebuild).
  String? _profileUid;
  Stream<AppUser?>? _profile;

  @override
  void initState() {
    super.initState();
    _bootstrap = _start();
  }

  Future<String> _start() async {
    final uid = await Services.auth.ensureSignedIn();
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
        if (_profileUid != uid) {
          _profileUid = uid;
          _profile = Services.auth.watchProfile(uid);
        }
        return StreamBuilder<AppUser?>(
          stream: _profile,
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
            return HomeShell.forUser(user);
          },
        );
      },
    );
  }
}
