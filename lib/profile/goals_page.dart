// Changing the daily goals (FP-16, 2.1.–2.5.).
import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../nutrition/nutrition.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import '../theme/widgets.dart' show fmt;
import 'nutrition_calculator.dart';
import 'profile.dart';
import 'validators.dart';

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  final _form = GlobalKey<FormState>();
  late final NutritionGoals? _now = context.dataNow.goalsOn(context.dataNow.today);
  late final _kcal = TextEditingController(text: _now?.kcal.toString());
  late final _protein = TextEditingController(text: _now?.proteinG.toString());
  late final _carbs = TextEditingController(text: _now?.carbsG.toString());
  late final _fat = TextEditingController(text: _now?.fatG.toString());
  late final _water = TextEditingController(text: '${_now?.waterMl ?? 2500}');

  @override
  void dispose() {
    for (final c in [_kcal, _protein, _carbs, _fat, _water]) {
      c.dispose();
    }
    super.dispose();
  }

  int _value(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;
  int get _fromMacros => _value(_protein) * 4 + _value(_carbs) * 4 + _value(_fat) * 9;

  void _useCalculated() {
    final d = context.profileNow.data;
    final p = d?.profile;
    if (d?.weightKg == null || p == null || !p.hasRequiredFields) return;
    final g = calculateNutritionGoals(
      gender: p.gender!,
      weightKg: d!.weightKg!,
      heightCm: p.heightCm!,
      age: ageOn(p.birthDate!, DateTime.now()),
      activity: p.activityLevel!,
      goal: p.weightGoal!,
    );
    setState(() {
      _kcal.text = '${g.kcal}';
      _protein.text = '${g.proteinG}';
      _carbs.text = '${g.carbsG}';
      _fat.text = '${g.fatG}';
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l = context.l10n;
    final goals = NutritionGoals(
      kcal: _value(_kcal),
      proteinG: _value(_protein),
      carbsG: _value(_carbs),
      fatG: _value(_fat),
      waterMl: _value(_water),
    );
    final off = mismatchedMacroKcal(goals.kcal, goals.proteinG, goals.carbsG, goals.fatG);
    if (off != null) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(l.msgGoalsMismatch(fmt(context, off))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.edit)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.save)),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    await context.dataNow.saveGoals(goals);
    if (!mounted) return;
    showSnack(context, l.msgSaved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    Widget field(TextEditingController ctl, String label, int min, int max, [Color? color]) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            controller: ctl,
            keyboardType: TextInputType.number,
            style: numberStyle(22, color: c.ink),
            decoration: InputDecoration(
              labelText: label,
              errorMaxLines: 3,
              prefixIcon: color == null
                  ? null
                  : Center(
                      widthFactor: 1,
                      child: Container(
                          width: 6,
                          height: 24,
                          decoration: BoxDecoration(
                              color: color, borderRadius: BorderRadius.circular(2)))),
            ),
            validator: (v) => fieldError(l, label, checkIntRange(v ?? '', min, max)),
            onChanged: (_) => setState(() {}),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.editGoals)),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: pagePadding(context, top: 8, bottom: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            field(_kcal, l.energyKcal, 1000, 6000),
            field(_protein, '${l.protein}, ${l.unitG}', 0, 400, c.protein),
            field(_carbs, '${l.carbs}, ${l.unitG}', 0, 800, c.carbs),
            field(_fat, '${l.fat}, ${l.unitG}', 0, 300, c.fat),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 16),
              child: Text(l.goalsFromMacros(fmt(context, _fromMacros)), style: context.text.titleSmall),
            ),
            field(_water, l.waterGoal, 500, 6000, c.water),
            Text(l.goalsPageHint, style: context.text.bodySmall),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: Text(l.save)),
            TextButton(onPressed: _useCalculated, child: Text(l.useCalculated)),
          ]),
        ),
      ),
    );
  }
}
