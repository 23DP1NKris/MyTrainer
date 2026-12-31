// Decides which screen the user sees: sign-in, the blocked-account notice
// (FP-09), the mandatory profile form after registration (FP-04), or the app.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent, AuthState;

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../common/navigation.dart';
import '../data/app_data.dart';
import '../data/backend.dart';
import '../data/local_store.dart';
import '../profile/profile_controller.dart';
import '../profile/profile_form_page.dart';
import '../profile/profile_repository.dart';
import '../profile/notifications_page.dart';
import '../reminders/reminders.dart';
import '../shell/app_shell.dart';
import 'intro_page.dart';
import 'login_page.dart';
import 'new_password_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _repo = ProfileRepository();
  late final StreamSubscription<AuthState> _sub;
  ProfileController? _profile;
  String? _userId;
  ReminderScheduler? _reminders;

  @override
  void initState() {
    super.initState();
    _setUser(_repo.currentUser?.id);
    _sub = _repo.auth.onAuthStateChange.listen((s) {
      _setUser(s.session?.user.id);
      if (s.event == AuthChangeEvent.passwordRecovery) {
        appNavigatorKey.currentState?.push(
            MaterialPageRoute<void>(builder: (_) => NewPasswordPage(repository: _repo)));
      }
    }, onError: (Object e) => debugPrint('Sign-in link not accepted: $e'));
  }

  // Only a different user matters; token refreshes and the re-check of the
  // password in "change password" keep the current screens.
  void _setUser(String? id) {
    if (id == _userId) return;
    // Screens opened for the previous user (profile, sign-up) are closed.
    appNavigatorKey.currentState?.popUntil((route) => route.isFirst);
    final oldProfile = _profile;
    final oldData = session.data;
    _userId = id;
    _profile = id == null ? null : (ProfileController(_repo)..load());
    session.set(null, null);
    unreadMessages.value = 0;
    _reminders?.stop();
    _reminders = null;
    if (mounted) setState(() {});
    // Disposed once the screens that listen to them are gone.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      oldProfile?.dispose();
      oldData?.dispose();
    });
    if (id != null) _openData(id);
  }

  Future<void> _openData(String id) async {
    final data = AppData(
        userId: id, store: await SqliteStore.open(id), backend: SupabaseBackend());
    await data.open();
    if (!mounted || _userId != id) {
      data.dispose();
      return;
    }
    final profile = _profile!..follow(data);
    data.onSynced = () async {
      await profile.refresh();
      await checkMessages(data);
    };
    session.set(data, profile);
    _reminders =
        ReminderScheduler(data, () => profile.data?.profile.workoutsPerWeek ?? 3);
    setState(() {});
    unawaited(data.sync());
  }

  @override
  void dispose() {
    _sub.cancel();
    _profile?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (profile == null) {
      return ValueListenableBuilder(
        valueListenable: introSeen,
        builder: (_, seen, _) =>
            seen ? LoginPage(repository: _repo) : IntroPage(onDone: introSeen.done),
      );
    }
    return ListenableBuilder(
      listenable: profile,
      builder: (context, _) {
        final data = profile.data;
        if (data == null || (data.isComplete && session.data == null)) {
          return profile.error != null
              ? _LoadError(controller: profile)
              : const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (data.profile.blocked) {
          return _Blocked(reason: data.profile.blockReason ?? '', repository: _repo);
        }
        if (!data.isComplete) {
          return ProfileFormPage(controller: profile, onboarding: true);
        }
        return const AppShell();
      },
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.controller});
  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.errLoadProfile, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(serverError(l, controller.error!), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: controller.load, child: Text(l.retry)),
              TextButton(
                onPressed: controller.repository.signOut,
                child: Text(l.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// FP-09: a blocked account can't use the app; KĻ-05 shows the reason.
class _Blocked extends StatelessWidget {
  const _Blocked({required this.reason, required this.repository});
  final String reason;
  final ProfileRepository repository;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.block, size: 48, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 16),
              Text(l.errBlocked(reason), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: repository.signOut, child: Text(l.signOut)),
            ],
          ),
        ),
      ),
    );
  }
}

