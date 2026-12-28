// Profile form (input data 1.4.–1.12.). Shown right after registration,
// where it can't be skipped (FP-04), and from the profile screen (FP-11).
import 'package:flutter/material.dart';

import '../common/language_menu.dart';
import '../common/messages.dart';
import 'profile.dart';
import 'profile_controller.dart';
import 'validators.dart';

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key, required this.controller, this.onboarding = false, this.onSave});

  final ProfileController controller;

  /// First fill-in after registration: no way back until it is saved.
  final bool onboarding;

  /// An administrator corrects somebody else's data (FP-62). Body weight is
  /// the user's own diary, so it isn't shown then.
  final Future<void> Function(Profile)? onSave;

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _form = GlobalKey<FormState>();
  late final ProfileData _data = widget.controller.data!;
  late final Profile _p = _data.profile;

  late final _username = TextEditingController(text: _p.username ?? '');
  late final _height = TextEditingController(text: _p.heightCm?.toString() ?? '');
  late final _weight = TextEditingController();
  late Gender? _gender = _p.gender;
  late DateTime? _birthDate = _p.birthDate;
  late ActivityLevel? _activity = _p.activityLevel;
  late WeightGoal? _goal = _p.weightGoal;
  late int? _workouts = _p.workoutsPerWeek;
  late bool _consent = _p.leaderboardConsent;

  bool _busy = false;
  bool _submitted = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_data.weightKg != null && _weight.text.isEmpty) {
      _weight.text = formatWeight(context, _data.weightKg!);
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(now.year - 100, now.month, now.day),
      lastDate: DateTime(now.year - 14, now.month, now.day),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    final l = context.l10n;
    setState(() => _submitted = true);
    final valid = _form.currentState!.validate();
    if (!valid || _gender == null || _birthDate == null || checkBirthDate(_birthDate, DateTime.now()) != null) {
      return;
    }
    final username = _username.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = widget.controller.repository;
      if (username.toLowerCase() != (_p.username ?? '').toLowerCase() &&
          !await repo.usernameAvailable(username)) {
        setState(() => _error = l.errTaken);
        return;
      }
      final profile = Profile(
        id: _p.id,
        username: username,
        role: _p.role,
        blocked: _p.blocked,
        blockReason: _p.blockReason,
        gender: _gender,
        birthDate: _birthDate,
        heightCm: int.parse(_height.text.trim()),
        activityLevel: _activity,
        weightGoal: _goal,
        workoutsPerWeek: _workouts,
        leaderboardConsent: _consent,
        restSeconds: _p.restSeconds,
      );
      final goalsUpdated = widget.onSave == null &&
          await widget.controller.save(profile, parseWeight(_weight.text)!);
      await widget.onSave?.call(profile);
      if (!mounted) return;
      if (!widget.onboarding) {
        showSnack(context, goalsUpdated ? l.profileSavedGoalsUpdated : l.profileSaved);
        Navigator.of(context).pop();
      }
      // In onboarding AuthGate now opens the app by itself.
    } catch (e) {
      if (mounted) setState(() => _error = serverError(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final errorStyle = TextStyle(color: theme.colorScheme.error, fontSize: 12);
    final birthError = _submitted
        ? fieldError(l, l.birthDate, checkBirthDate(_birthDate, DateTime.now()))
        : null;
    final genderError = _submitted && _gender == null
        ? fieldError(l, l.gender, const RuleError(FieldRule.required))
        : null;
    String? required<T>(T? v, String field) =>
        v == null ? fieldError(l, field, const RuleError(FieldRule.required)) : null;

    return PopScope(
      canPop: !widget.onboarding,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.onboarding ? l.completeProfileTitle : l.editProfile),
          automaticallyImplyLeading: !widget.onboarding,
          actions: [
            if (widget.onboarding) ...[
              const LanguageMenuButton(),
              IconButton(
                tooltip: l.signOut,
                icon: const Icon(Icons.logout),
                onPressed: widget.controller.repository.signOut,
              ),
            ],
          ],
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            autovalidateMode:
                _submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.onboarding) ...[
                  Text(l.completeProfileIntro, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 20),
                ],
                TextFormField(
                  controller: _username,
                  decoration: InputDecoration(
                    labelText: l.username,
                    errorMaxLines: 3,
                  ),
                  maxLength: 20,
                  validator: (v) => fieldError(l, l.username, checkUsername(v ?? '')),
                ),
                const SizedBox(height: 4),
                Text(l.gender, style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                // One child for both, so a new error line doesn't shift the list and
                // reset the state of the fields below it.
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<Gender>(
                      segments: [
                        ButtonSegment(
                            value: Gender.female, label: Text(l.genderFemale)),
                        ButtonSegment(
                            value: Gender.male, label: Text(l.genderMale)),
                      ],
                      selected: {?_gender},
                      emptySelectionAllowed: true,
                      onSelectionChanged: (s) => setState(() => _gender = s.isEmpty ? null : s.first),
                    ),
                    if (genderError != null)
                      Padding(padding: const EdgeInsets.only(top: 6, left: 12), child: Text(genderError, style: errorStyle)),
                  ],
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickBirthDate,
                  borderRadius: BorderRadius.circular(4),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l.birthDate,
                      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
                      errorText: birthError,
                      errorMaxLines: 3,
                    ),
                    isEmpty: _birthDate == null,
                    child: Text(_birthDate == null ? '' : formatDate(_birthDate!)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _height,
                        decoration: InputDecoration(
                          labelText: l.height,
                          suffixText: l.unitCm,
                          errorMaxLines: 4,
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => fieldError(l, l.height, checkIntRange(v ?? '', 100, 250)),
                      ),
                    ),
                    if (widget.onSave == null) const SizedBox(width: 12),
                    if (widget.onSave == null) Expanded(
                      child: TextFormField(
                        controller: _weight,
                        decoration: InputDecoration(
                          labelText: l.weight,
                          suffixText: l.unitKg,
                          errorMaxLines: 4,
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => fieldError(l, l.weight, checkWeight(v ?? '')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<ActivityLevel>(
                  initialValue: _activity,
                  decoration: InputDecoration(labelText: l.activityLevel, errorMaxLines: 3),
                  items: [
                    for (final a in ActivityLevel.values)
                      DropdownMenuItem(value: a, child: Text(activityLabel(l, a))),
                  ],
                  onChanged: (v) => setState(() => _activity = v),
                  validator: (v) => required(v, l.activityLevel),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<WeightGoal>(
                  initialValue: _goal,
                  decoration: InputDecoration(labelText: l.weightGoal, errorMaxLines: 3),
                  items: [
                    for (final g in WeightGoal.values)
                      DropdownMenuItem(value: g, child: Text(goalLabel(l, g))),
                  ],
                  onChanged: (v) => setState(() => _goal = v),
                  validator: (v) => required(v, l.weightGoal),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: _workouts,
                  decoration: InputDecoration(labelText: l.workoutsPerWeek, errorMaxLines: 3),
                  items: [
                    for (var i = 1; i <= 7; i++) DropdownMenuItem(value: i, child: Text('$i')),
                  ],
                  onChanged: (v) => setState(() => _workouts = v),
                  validator: (v) => required(v, l.workoutsPerWeek),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.leaderboardConsent),
                  subtitle: Text(l.leaderboardConsentHint),
                  value: _consent,
                  onChanged: (v) => setState(() => _consent = v),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_error!,
                        style: TextStyle(color: theme.colorScheme.error), textAlign: TextAlign.center),
                  ),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: _busy
                      ? const SizedBox(
                          height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
