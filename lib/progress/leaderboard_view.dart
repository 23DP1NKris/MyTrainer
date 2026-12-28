import 'package:flutter/material.dart';

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/widgets.dart';
import 'leaderboard.dart';

/// The user's own index with its three parts.
class IndexPanel extends StatelessWidget {
  const IndexPanel({super.key, required this.table, this.onTap});
  final Leaderboard? table;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = table;
    final me = t?.me;
    return Panel(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.disciplineIndex, style: context.text.titleSmall),
        if (t == null || me == null)
          Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l.indexSoon, style: context.text.bodyMedium))
        else ...[
          Wrap(crossAxisAlignment: WrapCrossAlignment.end, spacing: 10, children: [
            Text('${me.value}', style: numberStyle(52, color: c.ink)),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: me.change == null || me.change == 0
                  ? Text(l.indexNoChange,
                      style: context.text.titleSmall?.copyWith(color: c.muted))
                  : ChangeMark(me.change!),
            ),
          ]),
          BeamScale(
            value: me.value.toDouble(),
            max: 100,
            minorStep: 5,
            majorStep: 25,
            semanticsLabel: '${l.disciplineIndex} ${me.value}',
          ),
          const SizedBox(height: 8),
          for (final (label, value) in [
            (l.indexNutrition, t.nutrition),
            (l.indexTraining, t.training),
            (l.indexWater, t.water),
          ])
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                Expanded(child: Text(label, style: context.text.bodyMedium)),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                        value: value / 100,
                        minHeight: 6,
                        color: c.ink,
                        backgroundColor: c.sunken),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(52),
                  child: Text(l.percentValue(value.round()),
                      textAlign: TextAlign.end, style: numberStyle(17, color: c.ink)),
                ),
              ]),
            ),
        ],
      ]),
    );
  }
}

class LeaderboardView extends StatelessWidget {
  const LeaderboardView({
    super.key,
    required this.table,
    required this.days,
    required this.onDays,
    required this.failed,
    required this.onChanged,
  });
  final Leaderboard? table;
  final int days;
  final ValueChanged<int> onDays;

  /// The table couldn't be read from the server just now.
  final bool failed;
  final Future<void> Function() onChanged;

  /// FP-50: takes effect at once, so it needs the server.
  Future<void> _consent(BuildContext context, bool value) async {
    final profile = context.profileNow;
    try {
      await profile.repository.setLeaderboardConsent(value);
      await profile.refresh();
      await onChanged();
    } catch (e) {
      if (context.mounted) showSnack(context, serverError(context.l10n, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final t = table;
    final consent = AppScope.of(context).profile?.data?.profile.leaderboardConsent ?? false;
    final rows = t?.listed.toList() ?? const <LeaderRow>[];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 6, children: [
        for (final d in const [7, 30])
          ChoiceChip(
            label: Text(d == 7 ? l.indexPeriod7 : l.indexPeriod30),
            labelStyle: TextStyle(color: d == days ? c.surface : c.ink),
            selected: d == days,
            onSelected: (_) => onDays(d),
          ),
      ]),
      const SizedBox(height: 10),
      if (failed)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: Text(
              [l.msgNeedsInternet, if (t != null) l.savedTable(formatDate(t.date))].join(' '),
              style: context.text.bodyMedium),
        ),
      if (t != null) ...[
        if (rows.isEmpty)
          EmptyState(text: l.leaderboardEmpty)
        else
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              for (final r in rows)
                Container(
                  color: r.isMe ? c.sunken : null,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  child: Row(children: [
                    SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(38),
                      child: Text('${r.rank}',
                          style: numberStyle(20, color: r.rank! <= 3 ? c.ink : c.muted)),
                    ),
                    Expanded(
                      child: Text(r.isMe ? '${r.username} (${l.you})' : r.username,
                          overflow: TextOverflow.ellipsis,
                          style: r.isMe ? context.text.titleMedium : context.text.bodyLarge),
                    ),
                    if (r.change != null && r.change != 0)
                      Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: ChangeMark(r.change!),
                      ),
                    Text('${r.value}', style: numberStyle(24, color: c.ink)),
                  ]),
                ),
            ]),
          ),
        const SizedBox(height: 8),
        IndexPanel(table: t),
        const SizedBox(height: 8),
        Text(
            [
              if (!failed) l.calculatedOn(formatDate(t.date)),
              l.indexExplained,
              if (!consent) l.notListed,
            ].join('. ').replaceAll('..', '.'),
            style: context.text.bodySmall),
        const SizedBox(height: 8),
      ] else if (!failed)
        const Padding(
            padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
      Panel(
        padding: EdgeInsets.zero,
        child: SwitchListTile(
          title: Text(l.leaderboardConsent, style: context.text.bodyLarge),
          subtitle: Text(l.leaderboardConsentHint, style: context.text.bodySmall),
          value: consent,
          onChanged: failed ? null : (v) => _consent(context, v),
        ),
      ),
    ]);
  }
}
