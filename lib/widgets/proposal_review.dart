import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../models/event.dart';
import '../models/facts.dart';
import '../models/goal.dart';
import '../models/goal_changes.dart';
import '../models/proposal.dart';
import '../outbox/proposal_notices.dart';
import 'hotkeys.dart';
import 'error_sheet.dart';
import 'day_timeline.dart';
import 'goal_editor.dart' show deadlineLabel;
import 'goal_fields.dart' show pickDeadline;
import 'goal_flows.dart' show pickRetryDeadline, settleDeadline;
import 'recap_markdown.dart';
import 'time_summary.dart';

/// [start] to [end] in a few words: "7:30 AM – 1:30 PM" in a day, or
/// with their dates, "Oct 1, 9:00 PM – Oct 2, 1:30 PM", across days.
String windowLabel(BuildContext context, DateTime start, DateTime end) {
  final strings = MaterialLocalizations.of(context);
  String time(DateTime t) =>
      strings.formatTimeOfDay(TimeOfDay.fromDateTime(t.toLocal()));
  final (from, to) = (start.toLocal(), end.toLocal());
  if (from.year == to.year && from.month == to.month && from.day == to.day) {
    return '${time(from)} – ${time(to)}';
  }
  return '${strings.formatShortMonthDay(from)}, ${time(from)} – '
      '${strings.formatShortMonthDay(to)}, ${time(to)}';
}

/// What [event] says the proposal does to it, as its [EventMark]: moved
/// (and from where), renamed, its actions or facts set, new, cancelled or
/// merged -- and by whom -- against [calendar], the calendar's own event,
/// if it has one; nothing for one as planned. [changed] since the user
/// last looked.
EventMark proposalMark(
  ProposalEvent event, {
  Event? calendar,
  bool changed = false,
  bool selected = false,
  required String Function(DateTime) time,
}) {
  final by = switch (event.decidedBy) {
    DecidedBy.claude => 'Claude',
    DecidedBy.user => 'you',
    null => null,
  };
  final what = [
    // A historical note revisits it: its times stay as they are.
    if (event.revisited) 'Revisited',
    ...switch (event.status) {
      // What the layer did to it, by what did it: nothing decided it.
      _ when event.cut => ['Cut by ${event.impliedByName}'],
      ProposalEventStatus.created => ['New'],
      ProposalEventStatus.cancelled => [
        '${event.covered ? 'Covered by ${event.impliedByName}' : 'Cancelled'}, '
            '${followThroughSays(event)}',
      ],
      ProposalEventStatus.merged => ['Merged'],
      ProposalEventStatus.adjusted => [
        if (event.moved)
          'Moved, was ${time(event.plannedStart ?? event.start)}–'
              '${time(event.plannedEnd ?? event.end)}',
        if (calendar != null && calendar.summary != event.summary) 'Renamed',
        if (calendar != null && !_same(calendar.actionIds, event.actionIds))
          'New actions',
        if (calendar != null &&
            Facts.fromJson(calendar.properties['facts']) !=
                Facts.fromJson(event.facts))
          'New facts',
        if (calendar != null && !listEquals(calendar.goals, event.goals))
          'New goals',
        if (calendar == null && !event.moved) 'Changed',
      ],
      ProposalEventStatus.onSchedule || ProposalEventStatus.planned => [
        if (changed && !event.revisited) 'As planned',
      ],
    },
  ];
  if (what.isEmpty) return EventMark(changed: changed, selected: selected);
  return EventMark(
    label: [what.join(' · '), ?by].join(' · '),
    icon: switch (event.status) {
      _ when event.cut => Icons.content_cut,
      ProposalEventStatus.cancelled ||
      ProposalEventStatus.merged => Icons.close,
      ProposalEventStatus.created => Icons.add,
      _ when event.revisited => Icons.update,
      _ => null,
    },
    changed: changed,
    selected: selected,
  );
}

/// Whether [event], cancelled or covered, counts against follow-through,
/// and against whom: "a change of plan", "counts against Sam (Reliable)".
String followThroughSays(ProposalEvent event) =>
    !(event.countsAgainstFollowThrough ?? true)
    ? 'a change of plan'
    : event.followThrough.isEmpty
    ? 'counts against follow-through'
    : 'counts against ${event.followThrough.join(', ')}';

bool _same(List<String> a, List<String> b) =>
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((same) => same);

/// The header over the Events page while a compaction proposal is open:
/// what happened from its window's start to its `through`, to confirm, in
/// one row over its details ([joined] to them: they read as one block).
/// "Confirm" calls [onConfirm]; the note button, [onNote]; its menu's
/// "Notes", [onNotes]. While a note is open it's waiting for Claude, and
/// can't be confirmed. One whose apply stopped partway offers to
/// [onRetry]. Tapping its heading calls [onGoTo]; its menu offers to
/// [onAbandon] it. [changes] events changed since the user last looked.
/// Why one no longer plans, if it doesn't, is said at the foot of the
/// page (ProposalProblemStatus), not here, where a long one hid the
/// calendar.
/// Its menu offers to [onHide] it, to show the calendar under it, or --
/// [hidden] -- to show it again; while it's hidden, or shown as it last
/// planned, a line under it says so. With trait fact summaries to
/// rewrite, its menu offers to [onFacts] show them; with stories of
/// traits done well to add, to [onStories] show those.
/// While [busy], nothing can be tapped; nor while [closing] -- confirming,
/// finishing or abandoning it, which it names -- waits to save.
class ProposalBar extends StatelessWidget {
  const ProposalBar({
    super.key,
    required this.proposal,
    this.busy = false,
    this.closing,
    this.changes = 0,
    this.joined = false,
    this.onConfirm,
    this.onNote,
    this.onNotes,
    this.onRetry,
    this.onGoTo,
    this.onAbandon,
    this.hidden = false,
    this.onHide,
    this.onFacts,
    this.onStories,
    this.onUnsure,
    this.onRevisited,
    this.onNext,
    this.nextTooltip,
    this.onStepBack,
    this.onStepOn,
    this.progress,
  });

  final Proposal proposal;

  /// Steps to the next thing to review, in guided review: while there's
  /// one, "Next" is where "Confirm" is, and a smaller "Confirm" is at the
  /// bar's other end. [nextTooltip] says what's next.
  final VoidCallback? onNext;
  final String? nextTooltip;

  /// Back to the thing before what's shown (P), and on to the one
  /// after (N), reviewed or not: arrows by Next or Confirm while there's
  /// [progress] to show, each greyed out with nowhere to go.
  final VoidCallback? onStepBack;
  final VoidCallback? onStepOn;

  /// How far guided review has got, under the bar's row.
  final Widget? progress;
  final VoidCallback? onFacts;
  final VoidCallback? onStories;

  /// Goes to the first thing Claude's unsure of, which a chip by its
  /// window counts, while there's any.
  final VoidCallback? onUnsure;

  /// Goes to the first of the settled events it revisits for historical notes,
  /// which a line under it names.
  final VoidCallback? onRevisited;
  final bool busy;

  /// What's waiting to save that confirms, finishes or abandons it: "Confirm
  /// what happened".
  final String? closing;
  final int changes;

  /// Whether its details are right under it, sharing its color.
  final bool joined;
  final VoidCallback? onConfirm;
  final VoidCallback? onNote;
  final VoidCallback? onNotes;
  final VoidCallback? onRetry;
  final VoidCallback? onGoTo;
  final VoidCallback? onAbandon;

  /// Whether it's hidden: the calendar's shown under it.
  final bool hidden;
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final band = reviewColors(colors);
    final window = windowLabel(context, proposal.windowStart, proposal.through);
    // Nothing more of it, till that's saved.
    final busy = this.busy || closing != null;
    final open = proposal.openFeedback.length;
    final notes = [
      for (final f in proposal.feedback)
        if (f.status != FeedbackStatus.withdrawn) f,
    ].length;
    final stopped = proposal.state == ProposalState.applying;
    final muted = colors.onSurfaceVariant;
    final strings = MaterialLocalizations.of(context);
    final revisited = hidden ? const <ProposalEvent>[] : proposal.revisited;
    final revisits = [
      for (final e in revisited)
        '${e.summary ?? '(no summary)'}, '
            '${strings.formatMediumDate(e.start.toLocal())}',
    ];
    // Stepping through what to review, with more to see.
    final guided = onNext != null && !stopped && !hidden;
    final revisiting =
        'Historical notes revisit ${revisits.join('; ')}: what happened '
        'changes, not when.';
    // What's out of the ordinary, a line each, under the row.
    final status = <(IconData, String, Color)>[
      if (closing case final closing?)
        (
          Icons.cloud_upload_outlined,
          '“$closing” is waiting to save: it goes as soon as it can. '
              "What came of it shows here, even if it's sent with the app "
              'closed.',
          colors.secondary,
        )
      else if (stopped)
        (
          Icons.error_outline,
          proposal.lastPlanned && !hidden
              ? 'Applying it stopped partway. Retry to finish. Shown as '
                    "it's being applied."
              : 'Applying it stopped partway. Retry to finish.',
          colors.error,
        )
      else if (open > 0)
        (
          Icons.hourglass_top,
          'Waiting for Claude: $open note${open == 1 ? '' : 's'} open. '
              'Claude picks ${open == 1 ? 'it' : 'them'} up on its next '
              'run, or ask it in a conversation.',
          colors.secondary,
        ),
      if (hidden)
        (
          Icons.visibility_off_outlined,
          proposal.plans || stopped
              ? 'Hidden: the calendar is shown as it is, to look at. Show '
                    'the proposal again to make changes.'
              : 'Hidden: the calendar is shown as it is, and changes go '
                    'straight to it. Fix what the proposal no longer fits, '
                    'and it shows again once it does.',
          colors.secondary,
        )
      else if (!proposal.plans && !stopped)
        (
          Icons.history,
          proposal.lastPlanned
              ? 'Shown as it last planned. Hide it to see and fix the '
                    'calendar under it.'
              : 'Hide it to see and fix the calendar under it.',
          colors.error,
        ),
      if (revisited.isNotEmpty) (Icons.update, revisiting, colors.secondary),
    ];
    return Material(
      color: Color.alphaBlend(band.tint, colors.surfaceContainerLow),
      shape: Border(
        top: BorderSide(color: band.line, width: 2),
        bottom: joined
            ? BorderSide.none
            : BorderSide(color: band.line, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 2, 0, 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Confirming without stepping through the rest: away
                // from Next, so it isn't tapped for it.
                if (guided)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Tooltip(
                      message: open > 0
                          ? 'Waiting for Claude to answer your notes'
                          : 'Confirm $window happened as shown, without '
                                'reviewing the rest',
                      child: HotkeyHint(
                        Hotkey.confirmProposal,
                        child: OutlinedButton.icon(
                          onPressed: busy || !proposal.confirmable
                              ? null
                              : onConfirm,
                          style: _small.copyWith(
                            textStyle: WidgetStatePropertyAll(
                              theme.textTheme.labelMedium,
                            ),
                          ),
                          icon: const Icon(Icons.check, size: 16),
                          label: const Text('Confirm'),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: InkWell(
                    onTap: onGoTo,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  window,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              if ((proposal.recap?.unsure.length ?? 0)
                                  case final n
                                  when n > 0 && onUnsure != null && !hidden)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: _UnsureChip(
                                    count: n,
                                    onTap: busy ? null : onUnsure,
                                  ),
                                ),
                            ],
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: hidden
                                      ? 'Hidden · showing the calendar'
                                      : 'To confirm · rev ${proposal.revision}',
                                ),
                                if (changes > 0 && !stopped)
                                  TextSpan(
                                    text: ' · $changes changed',
                                    style: TextStyle(color: colors.secondary),
                                  ),
                                if (proposal.factSummaries.length case final n
                                    when n > 0 && !hidden)
                                  TextSpan(
                                    text: ' · $n fact${n == 1 ? '' : 's'}',
                                  ),
                                if (proposal.traitExamples.length case final n
                                    when n > 0 && !hidden)
                                  TextSpan(
                                    text: ' · $n stor${n == 1 ? 'y' : 'ies'}',
                                  ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                if (progress != null && !stopped && !hidden) ...[
                  HotkeyHint(
                    Hotkey.reviewPrevious,
                    child: IconButton(
                      tooltip: 'Back to the one before',
                      visualDensity: VisualDensity.compact,
                      onPressed: busy ? null : onStepBack,
                      icon: const Icon(Icons.chevron_left),
                    ),
                  ),
                  HotkeyHint(
                    Hotkey.reviewNext,
                    child: IconButton(
                      tooltip: 'On to the one after',
                      visualDensity: VisualDensity.compact,
                      onPressed: busy ? null : onStepOn,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ),
                  const SizedBox(width: 2),
                ],
                if (this.busy)
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else if (stopped)
                  FilledButton.icon(
                    onPressed: busy ? null : onRetry,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Retry'),
                    style: _compact,
                  )
                else if (guided)
                  Tooltip(
                    message: nextTooltip ?? 'Next to review',
                    child: HotkeyHint(
                      Hotkey.reviewUnseen,
                      child: FilledButton(
                        onPressed: busy ? null : onNext,
                        style: _compact,
                        child: const Text('Next'),
                      ),
                    ),
                  )
                else
                  Tooltip(
                    message: open > 0
                        ? 'Waiting for Claude to answer your notes'
                        : 'Confirm $window happened as shown',
                    child: HotkeyHint(
                      Hotkey.confirmProposal,
                      child: FilledButton(
                        onPressed: busy || !proposal.confirmable
                            ? null
                            : onConfirm,
                        style: _compact,
                        child: const Text('Confirm'),
                      ),
                    ),
                  ),
                if (!stopped)
                  IconButton(
                    tooltip: 'Note for Claude',
                    visualDensity: VisualDensity.compact,
                    onPressed: busy ? null : onNote,
                    icon: const Icon(Icons.add_comment_outlined),
                  ),
                PopupMenuButton<VoidCallback>(
                  tooltip: 'More',
                  enabled: !busy,
                  onSelected: (action) => action(),
                  itemBuilder: (context) => [
                    if (onNotes case final notesOf?
                        when notes > 0 || proposal.warnings.isNotEmpty)
                      PopupMenuItem(
                        value: notesOf,
                        child: Text('Notes for Claude ($notes)'),
                      ),
                    if (onFacts case final facts?
                        when proposal.factSummaries.isNotEmpty)
                      PopupMenuItem(
                        value: facts,
                        child: Text(
                          'Facts it rewrites '
                          '(${proposal.factSummaries.length})',
                        ),
                      ),
                    if (onStories case final stories?
                        when proposal.traitExamples.isNotEmpty ||
                            proposal.settledTraitExamples.isNotEmpty)
                      PopupMenuItem(
                        value: stories,
                        child: Text(
                          'Stories it adds '
                          '(${proposal.traitExamples.length})',
                        ),
                      ),
                    if (onGoTo case final goTo?)
                      PopupMenuItem(value: goTo, child: const Text('Go to it')),
                    if (onHide case final hide?)
                      PopupMenuItem(
                        value: hide,
                        child: Text(hidden ? 'Show proposal' : 'Hide proposal'),
                      ),
                    if (onAbandon case final abandon?)
                      PopupMenuItem(
                        value: abandon,
                        child: const Text('Abandon it'),
                      ),
                  ],
                ),
              ],
            ),
            if (progress case final progress? when !hidden && !stopped)
              Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 2),
                child: progress,
              ),
            for (final (icon, text, color) in status)
              InkWell(
                // The line naming what historical notes revisit goes there.
                onTap: revisited.isNotEmpty && text == revisiting
                    ? onRevisited
                    : null,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(icon, size: 16, color: color),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          text,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The header's buttons: no taller than its row.
  static final _compact = FilledButton.styleFrom(
    visualDensity: VisualDensity.compact,
    padding: const EdgeInsets.symmetric(horizontal: 12),
  );

  /// Confirming, beside Next: smaller, and quieter.
  static final _small = OutlinedButton.styleFrom(
    visualDensity: VisualDensity.compact,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    minimumSize: const Size(0, 32),
  );
}

/// What came of changes to the proposal sent from the queue -- maybe with
/// the app closed -- each said until it's dismissed ([onDismiss]): an edit
/// that replaced Claude's newer changes, or what a confirm came to.
class ProposalNoticesBanner extends StatelessWidget {
  const ProposalNoticesBanner({
    super.key,
    required this.notices,
    required this.onDismiss,
  });

  final List<ProposalNotice> notices;
  final ValueChanged<ProposalNotice> onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.secondaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final notice in notices)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      switch (notice.kind) {
                        ProposalNoticeKind.applied =>
                          Icons.check_circle_outline,
                        ProposalNoticeKind.abandoned => Icons.delete_outline,
                        _ => Icons.info_outline,
                      },
                      size: 20,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notice.text,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                        if (notice.message case final message?
                            when notice.kind != ProposalNoticeKind.applied &&
                                notice.kind != ProposalNoticeKind.replaced)
                          Text(
                            message,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                        for (final warning in notice.warnings)
                          Text(
                            '• $warning',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => onDismiss(notice),
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// What the notes sheet was closed to do.
sealed class NotesSheetAction {
  const NotesSheetAction();
}

/// Withdraw [feedback].
final class WithdrawNote extends NotesSheetAction {
  const WithdrawNote(this.feedback);
  final ProposalFeedback feedback;
}

/// Leave another note.
final class AddNote extends NotesSheetAction {
  const AddNote();
}

/// Shows [proposal]'s notes for Claude -- each with Claude's reply beside
/// it, once it's answered, or else a button to withdraw it -- and its
/// warnings. [names] names the events notes are about, by id, and
/// [noteNames] the time notes.
Future<NotesSheetAction?> showProposalNotesSheet(
  BuildContext context,
  Proposal proposal, {
  Map<String, String> names = const {},
  Map<String, String> noteNames = const {},
}) => showModalBottomSheet<NotesSheetAction>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final notes = [
      for (final f in proposal.feedback)
        if (f.status != FeedbackStatus.withdrawn) f,
    ];
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text('Notes for Claude', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            "Claude revises what happened from them. While one's waiting "
            "for Claude's answer, this can't be confirmed.",
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          if (notes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No notes yet.'),
            ),
          for (final note in notes)
            _NoteCard(
              note: note,
              about: names[note.eventId] ?? noteNames[note.noteId],
              onWithdraw: note.open && note.byUser
                  ? () => Navigator.of(context).pop(WithdrawNote(note))
                  : null,
            ),
          if (proposal.warnings.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Warnings', style: theme.textTheme.titleSmall),
            for (final warning in proposal.warnings)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('• $warning'),
              ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(const AddNote()),
              icon: const Icon(Icons.add_comment_outlined, size: 18),
              label: const Text('Note for Claude'),
            ),
          ),
        ],
      ),
    );
  },
);

/// One note: who left it, on what, and Claude's reply beside it.
class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, this.about, this.onWithdraw});

  final ProposalFeedback note;
  final String? about;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final small = theme.textTheme.bodySmall;
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    [
                      note.byUser ? 'You' : 'The server',
                      if (about != null) 'on “$about”',
                    ].join(', '),
                    style: small?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
                if (note.open)
                  Text(
                    'Waiting for Claude',
                    style: small?.copyWith(color: colors.secondary),
                  ),
                if (onWithdraw != null)
                  TextButton(
                    onPressed: onWithdraw,
                    child: const Text('Withdraw'),
                  )
                else
                  const SizedBox(width: 8, height: 40),
              ],
            ),
            if (note.quoted case final quoted?)
              Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 2),
                child: Text(
                  'Answering Claude: “$quoted”',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: small?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(note.body),
            ),
            if (note.reply case final reply?)
              Container(
                margin: const EdgeInsets.only(top: 8, right: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Claude'
                      '${note.answeredIn == null ? '' : ', in revision ${note.answeredIn}'}',
                      style: small?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      reply,
                      style: TextStyle(color: colors.onSecondaryContainer),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Asks for a note for Claude, about one of [events] (by id, with its
/// name) or none, [about] to start with -- or, given a [subject], about
/// that. Returns its text and event, or null if it was called off.
Future<({String text, String? eventId})?> showProposalNoteDialog(
  BuildContext context, {
  Map<String, String> events = const {},
  String? about,
  String? subject,
}) => showDialog(
  context: context,
  builder: (context) =>
      _NoteDialog(events: events, about: about, subject: subject),
);

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.events, this.about, this.subject});

  final Map<String, String> events;
  final String? about;
  final String? subject;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _text = TextEditingController();
  late String? _about = widget.events.containsKey(widget.about)
      ? widget.about
      : null;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _leave() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop((text: text, eventId: _about));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SaveOrDiscard(
      changed: () => _text.text.trim().isNotEmpty,
      onSave: _leave,
      child: AlertDialog(
        title: const Text('Note for Claude'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Claude revises what happened from it, on its next run -- or '
                "ask it in a conversation. Until it's answered, this can't be "
                'confirmed.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              if (widget.subject case final subject?)
                Text(subject, style: theme.textTheme.titleSmall)
              else if (widget.events.isNotEmpty)
                FieldHotkey(
                  'A',
                  child: DropdownButtonFormField<String?>(
                    initialValue: _about,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'About'),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All of it'),
                      ),
                      for (final MapEntry(:key, :value)
                          in widget.events.entries)
                        DropdownMenuItem(
                          value: key,
                          child: Text(value, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (value) => setState(() => _about = value),
                  ),
                ),
              const SizedBox(height: 12),
              FieldHotkey(
                'N',
                child: TextField(
                  controller: _text,
                  autofocus: true,
                  minLines: 2,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'What should Claude change?',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          HotkeyHint(
            Hotkey.save,
            child: FilledButton(
              onPressed: _text.text.trim().isEmpty ? null : _leave,
              child: const Text('Leave note'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Says the calendar changed since [proposal] was planned, so it was
/// planned again: [message], and the events that changed ([names]).
/// True to confirm it again, as it is now; else it's to be reviewed.
/// Asks whether to confirm [proposal]: what confirming does, and what of
/// it's [unreviewed] -- by section name, how many -- if any is. Confirm,
/// or Ctrl+Enter, says yes; Back, Esc or U, no.
Future<bool> showConfirmProposalDialog(
  BuildContext context,
  Proposal proposal, {
  List<(String, int)> unreviewed = const [],
}) async {
  final window = windowLabel(context, proposal.windowStart, proposal.through);
  final left = unreviewed.fold(0, (sum, s) => sum + s.$2);
  return await showDialog<bool>(
        context: context,
        builder: (context) => SaveHotkey(
          onSave: () => Navigator.of(context).pop(true),
          child: AlertDialog(
            title: const Text('Confirm it?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$window becomes what happened, as shown, and what it '
                  'adds is made.',
                ),
                if (left > 0) ...[
                  const SizedBox(height: 12),
                  Text(
                    '$left not yet reviewed: '
                    '${[for (final (name, n) in unreviewed) '$name $n'].join(', ')}.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              HotkeyHint(
                Hotkey.discard,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Back'),
                ),
              ),
              HotkeyHint(
                Hotkey.save,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Confirm'),
                ),
              ),
            ],
          ),
        ),
      ) ??
      false;
}

Future<bool> showRecheckedDialog(
  BuildContext context,
  Proposal proposal, {
  String? message,
  List<String> names = const [],
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => SaveHotkey(
        onSave: () => Navigator.of(context).pop(true),
        child: AlertDialog(
          title: const Text('The calendar changed'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message ??
                    'It changed since this was planned, so it was planned '
                        'again (revision ${proposal.revision}).',
              ),
              if (names.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('What changed:'),
                for (final name in names) Text('• $name'),
              ],
              const SizedBox(height: 12),
              Text(
                'Confirm ${windowLabel(context, proposal.windowStart, proposal.through)} '
                'again as it is now, or review it first?',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Review it'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirm again'),
            ),
          ],
        ),
      ),
    ) ??
    false;

/// What became of [note], as the timeline marks it.
ReviewNoteKind reviewNoteKind(ProposalNote note, {Proposal? of}) =>
    switch (note.use) {
      _ when note.compacted => ReviewNoteKind.compacted,
      // Taken in by the user's extending it, and left as that put it.
      NoteUse.annotates
          when (of?.inExtension(note.time) ?? false) &&
              note.decidedBy == DecidedBy.user =>
        ReviewNoteKind.extended,
      NoteUse.edge => ReviewNoteKind.setsEdge,
      NoteUse.annotates => ReviewNoteKind.annotated,
      NoteUse.ignored => ReviewNoteKind.ignored,
      NoteUse.unused => ReviewNoteKind.other,
    };

/// What the proposal does with [note], in words, and who said so: "Sets
/// the start of Breakfast", "Added to “Work” · you", "Left out · Claude".
/// [events] names the events, by id or key.
/// [extended]: whether the user took it in, extending the proposal.
String noteFate(
  ProposalNote note, {
  Map<String, String> events = const {},
  bool extended = false,
}) {
  if (note.compacted) return 'Compacted earlier';
  final event = events[note.eventId] ?? note.annotates;
  // The edge it sets, whatever else it's for.
  final edge = switch (events[note.edgeOf ?? '']) {
    _ when note.anchors.isNotEmpty =>
      'Sets the ${note.anchors.join(' and the ')}',
    final name? => 'Sets an edge of “$name”',
    _ when note.use == NoteUse.edge =>
      'Sets ${event == null ? 'an edge' : 'an edge of “$event”'}',
    _ => null,
  };
  final what = switch (note.use) {
    NoteUse.edge => null,
    NoteUse.annotates => 'Added to ${event == null ? 'an event' : '“$event”'}',
    NoteUse.ignored => 'Left out',
    NoteUse.unused => 'Not added: no event to add it to',
  };
  return [
    ?edge,
    ?what,
    ?switch (note.decidedBy) {
      DecidedBy.claude => 'Claude',
      DecidedBy.user when extended => 'you, extending what happened',
      DecidedBy.user => 'you',
      null => null,
    },
  ].join(' · ');
}

/// One of a run of things to review, in a [ProposalDetails] page: a
/// [badge] (on [badgeColor], or the primary color), its [title] and what it [says], [actions] beside it, then
/// which it is -- the [index]th of [count] -- and buttons to go to the one
/// before it ([onPrevious]) and after it ([onNext]), named [what]. Tapping
/// it calls [onTap].
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.badge,
    required this.title,
    required this.what,
    required this.index,
    required this.count,
    this.badgeColor,
    this.says,
    this.saysColor,
    this.actions = const [],
    this.onPrevious,
    this.onNext,
    this.onTap,
    this.titleLines = 2,
  });

  final IconData badge;
  final ({Color background, Color foreground})? badgeColor;
  final InlineSpan title;
  final String what;
  final int index;
  final int count;
  final String? says;
  final Color? saysColor;
  final List<Widget> actions;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onTap;

  /// How many lines [title] may take before it's cut short; null for
  /// all of it.
  final int? titleLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: badgeColor?.background ?? colors.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            badge,
            size: 14,
            color: badgeColor?.foreground ?? colors.onPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    title,
                    maxLines: titleLines,
                    overflow: titleLines == null ? null : TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (says case final says? when says.isNotEmpty)
                    Text(
                      says,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: saysColor ?? colors.tertiary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        ...actions,
        Text(
          '${index + 1}/$count',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        IconButton(
          tooltip: 'Previous $what',
          visualDensity: VisualDensity.compact,
          onPressed: onPrevious,
          icon: const Icon(Icons.keyboard_arrow_up),
        ),
        IconButton(
          tooltip: 'Next $what',
          visualDensity: VisualDensity.compact,
          onPressed: onNext,
          icon: const Icon(Icons.keyboard_arrow_down),
        ),
      ],
    );
  }
}

/// [time] as the device says times of day: "7:50 AM".
String _time(BuildContext context, DateTime time) =>
    MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(time.toLocal()));

/// One of the proposal's notes -- the [index]th of [count] -- its time and
/// text, and what became of it, with buttons to go to the note before it
/// ([onPrevious]) and after it ([onNext]). Tapping it, or its pencil,
/// calls [onEdit], to say what it's for. [events] names the events, by id
/// or key.
class ProposalNoteStrip extends StatelessWidget {
  const ProposalNoteStrip({
    super.key,
    required this.note,
    required this.index,
    required this.count,
    this.events = const {},
    this.onPrevious,
    this.onNext,
    this.onEdit,
    this.extended = false,
  });

  final ProposalNote note;
  final Map<String, String> events;

  /// Whether the user took it in, extending the proposal.
  final bool extended;
  final int index;
  final int count;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final kind =
        extended &&
            note.use == NoteUse.annotates &&
            note.decidedBy == DecidedBy.user
        ? ReviewNoteKind.extended
        : reviewNoteKind(note);
    return _DetailRow(
      badge: kind.icon,
      what: 'note',
      index: index,
      count: count,
      title: TextSpan(
        children: [
          TextSpan(
            text: '${_time(context, note.time)}  ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: note.text ?? '(no text)'),
        ],
      ),
      // All of it: the panels above the timeline scroll once they fill
      // half the page, so a long note can't push the timeline away.
      titleLines: null,
      says: noteFate(note, events: events, extended: extended),
      saysColor:
          kind == ReviewNoteKind.ignored || kind == ReviewNoteKind.compacted
          ? colors.onSurfaceVariant
          : null,
      actions: [
        if (onEdit != null)
          IconButton(
            tooltip: 'What this note is for',
            visualDensity: VisualDensity.compact,
            onPressed: onEdit,
            icon: const Icon(Icons.edit_note),
          ),
      ],
      onPrevious: onPrevious,
      onNext: onNext,
      onTap: onEdit,
    );
  }
}

/// One of the proposal's cancels -- the [index]th of [count] -- the event
/// that didn't happen, and whether that counts against follow-through,
/// and whose: its switch calls [onCounts] to say otherwise. With buttons
/// to go to the cancel before it ([onPrevious]) and after it ([onNext]),
/// and tapping it, [onTap], to show it.
class ProposalCancelStrip extends StatelessWidget {
  const ProposalCancelStrip({
    super.key,
    required this.event,
    required this.index,
    required this.count,
    this.onCounts,
    this.onPrevious,
    this.onNext,
    this.onTap,
  });

  final ProposalEvent event;
  final int index;
  final int count;
  final ValueChanged<bool>? onCounts;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final counts = event.countsAgainstFollowThrough ?? true;
    return _DetailRow(
      badge: Icons.close,
      what: 'cancel',
      index: index,
      count: count,
      title: TextSpan(
        children: [
          TextSpan(
            text: '${_time(context, event.start)}  ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: switch (event.summary) {
              final s? when s.isNotEmpty => s,
              _ => '(no summary)',
            },
          ),
        ],
      ),
      says: [
        if (event.covered) 'Covered by ${event.impliedByName}',
        if (!counts)
          'A change of plan: no one’s follow-through'
        else if (event.followThrough.isEmpty)
          'Counts against follow-through: no one’s tracked'
        else
          'Counts against ${event.followThrough.join(', ')}',
        ?switch (event.decidedBy) {
          DecidedBy.claude => 'Claude',
          DecidedBy.user => 'you',
          null => null,
        },
      ].join(' · '),
      saysColor: counts ? colors.error : colors.onSurfaceVariant,
      actions: [
        Tooltip(
          message: 'Counts against follow-through',
          child: Switch(
            value: counts,
            onChanged: onCounts,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 4),
      ],
      onPrevious: onPrevious,
      onNext: onNext,
      onTap: onTap,
    );
  }
}

/// A person, action, location or goal the proposal adds -- the [index]th
/// of [count] -- what it's called, the events it's used at ([uses]) -- or,
/// a goal, when it's due and who it's with and for ([about]) -- and,
/// once the user's [settled] it, how: made now, found among those there
/// ([settledAs] names it), or dropped. Tapping it, or its button, calls
/// [onSettle], to settle it, or say otherwise; with buttons to go to the
/// one before it ([onPrevious]) and after it ([onNext]).
class ProposalAdditionStrip extends StatelessWidget {
  const ProposalAdditionStrip({
    super.key,
    required this.addition,
    required this.index,
    required this.count,
    this.settled,
    this.settledAs,
    this.uses = const [],
    this.about,
    this.onSettle,
    this.onActivate,
    this.onPrevious,
    this.onNext,
  });

  final ProposalAddition addition;
  final int index;
  final int count;
  final AdditionSettled? settled;
  final String? settledAs;
  final List<String> uses;
  final String? about;
  final VoidCallback? onSettle;

  /// A new goal's: makes it now, active, asking when it's due.
  final VoidCallback? onActivate;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dropped = settled?.use == AdditionUse.drop;
    final goal = addition.kind == AdditionKind.goal;
    return _DetailRow(
      badge: dropped ? Icons.block : additionIcon(addition.kind),
      what: 'addition',
      index: index,
      count: count,
      title: TextSpan(
        children: [
          TextSpan(
            text: 'New ${addition.kind.label.toLowerCase()}  ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: addition.name,
            style: dropped
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
        ],
      ),
      says: [
        ?addition.detail,
        additionState(settled, settledAs),
        if (goal)
          ?about
        else if (!dropped)
          if (uses.isEmpty)
            'Not used at any event'
          else
            'At ${uses.join(', ')}',
      ].join(' · '),
      saysColor: settled == null ? colors.secondary : null,
      actions: [
        if (onActivate != null)
          IconButton(
            tooltip: 'Make it an active goal',
            visualDensity: VisualDensity.compact,
            onPressed: onActivate,
            icon: const Icon(Icons.play_arrow_outlined),
          ),
        if (onSettle != null)
          IconButton(
            tooltip: settled == null ? 'Settle it' : 'Change how it’s settled',
            visualDensity: VisualDensity.compact,
            onPressed: onSettle,
            icon: const Icon(Icons.rule),
          ),
      ],
      onPrevious: onPrevious,
      onNext: onNext,
      onTap: onSettle,
    );
  }
}

/// What a goal change does, in a few words, as the strip and sheet say
/// it: "mark done", "missed", "missed, try again by Sat, Oct 25",
/// "obsolete".
String goalChangeLabel(
  BuildContext context,
  String status, [
  String? retryDeadline,
  DeadlineFit? retryFit,
]) => switch (status) {
  'done' => 'mark done',
  'missed' when retryDeadline != null =>
    'missed, try again by ${deadlineLabel(context, retryDeadline)}'
        '${switch (retryFit) {
          ExtendParents() => ', extending its parents',
          MoveOut(to: null) => ', moved to the top level',
          MoveOut() => ', moved under another goal',
          null => '',
        }}',
  _ => goalStatuses[status]?.toLowerCase() ?? status,
};

/// How a goal change was [settled], in words: still to settle, applied
/// now, dropped, or changed.
String goalChangeState(GoalChangeSettled? settled) => switch (settled?.use) {
  null => 'To settle: made when it’s confirmed',
  GoalChangeUse.apply => 'Applied now · you',
  GoalChangeUse.drop => 'Dropped: the goal’s left alone · you',
  GoalChangeUse.change => 'Changed · you',
};

/// The badge of a goal change marking a goal [status].
IconData goalChangeIcon(String status) => switch (status) {
  'done' => Icons.check_circle_outline,
  'missed' => Icons.event_busy_outlined,
  'obsolete' => Icons.archive_outlined,
  _ => Icons.flag_outlined,
};

/// A goal the proposal concerns -- the [index]th of [count]: its [title],
/// where it sits ([path]), and what the proposal has of it. A [change] it
/// makes to the goal: what it marks it, the notes it came [from] and, once
/// the user's [settled] it, how (applied now, dropped, or changed). The
/// events [tagged] with the goal in what happened, named with their
/// shares -- or, with none, "No events tagged" when some might be
/// expected: the goal was [closed] in the window ("done 9:30 AM": the
/// user finished it, so the work on it is likely among the events), or
/// the change marks it done. Tapping it, or its button, calls
/// [onSettle], to settle its change, or say otherwise; [onApply] applies
/// the change now; [onTagged] shows the events tagged with it, to go to
/// one or tag another; with buttons to go to the one before it
/// ([onPrevious]) and after it ([onNext]).
class ProposalGoalStrip extends StatelessWidget {
  const ProposalGoalStrip({
    super.key,
    required this.title,
    required this.index,
    required this.count,
    this.change,
    this.settled,
    this.path = const [],
    this.from = const [],
    this.tagged = const [],
    this.closed,
    this.onSettle,
    this.onApply,
    this.onTagged,
    this.onPrevious,
    this.onNext,
  });

  final String title;
  final int index;
  final int count;
  final ProposalGoalChange? change;
  final GoalChangeSettled? settled;
  final List<String> path;

  /// The notes its change came from, named: "10:30 AM note".
  final List<String> from;

  /// The events tagged with it, named with their shares: "Robot, 9:00 AM
  /// (30m)".
  final List<String> tagged;

  /// How and when it was closed in the window, if it was: "done 9:30 AM".
  final String? closed;
  final VoidCallback? onSettle;
  final VoidCallback? onApply;
  final VoidCallback? onTagged;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Whether events tagged with it are to be expected: it was closed in
  /// the window, or the change marks it done.
  bool get expectsTagged => closed != null || change?.status == 'done';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final change = this.change;
    final dropped = settled?.use == GoalChangeUse.drop;
    final untagged = tagged.isEmpty && expectsTagged;
    return _DetailRow(
      badge: dropped
          ? Icons.block
          : change == null
          ? Icons.flag_outlined
          : goalChangeIcon(change.status),
      what: 'goal',
      index: index,
      count: count,
      title: TextSpan(
        children: [
          const TextSpan(
            text: 'Goal  ',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: title,
            style: dropped
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
          if (change != null && !dropped)
            TextSpan(
              text:
                  ' · ${goalChangeLabel(context, change.status, change.retryDeadline, change.retryFit)}',
            ),
        ],
      ),
      says: [
        if (path.isNotEmpty) path.join(' › '),
        if (from.isNotEmpty) 'from the ${from.join(', ')}',
        if (closed case final closed?) 'closed in it: $closed',
        if (change != null) goalChangeState(settled),
        if (tagged.isNotEmpty)
          'Tagged: ${tagged.join(', ')}'
        else if (expectsTagged)
          'No events tagged',
      ].join(' · '),
      saysColor: (change != null && settled == null) || untagged
          ? colors.secondary
          : null,
      actions: [
        if (onApply != null)
          IconButton(
            tooltip: 'Apply it now',
            visualDensity: VisualDensity.compact,
            onPressed: onApply,
            icon: const Icon(Icons.play_arrow_outlined),
          ),
        if (onSettle != null)
          HotkeyHint(
            Hotkey.settleGoal,
            child: IconButton(
              tooltip: settled == null
                  ? 'Settle it'
                  : 'Change how it’s settled',
              visualDensity: VisualDensity.compact,
              onPressed: onSettle,
              icon: const Icon(Icons.rule),
            ),
          ),
        if (onTagged != null)
          IconButton(
            tooltip: tagged.isEmpty ? 'Tag an event' : 'Tagged events',
            visualDensity: VisualDensity.compact,
            onPressed: onTagged,
            icon: Icon(tagged.isEmpty ? Icons.flag_outlined : Icons.flag),
          ),
      ],
      onPrevious: onPrevious,
      onNext: onNext,
      onTap: onSettle ?? onTagged,
    );
  }
}

/// What the user chose in [showTaggedEventsSheet].
sealed class TaggedEventsChoice {
  const TaggedEventsChoice();
}

/// Go to the event [eventId], tagged with the goal.
final class GoToTaggedEvent extends TaggedEventsChoice {
  const GoToTaggedEvent(this.eventId);
  final String eventId;
}

/// Tag another event with the goal.
final class TagAnotherEvent extends TaggedEventsChoice {
  const TagAnotherEvent();
}

/// Shows the events [tagged] with the goal [title] in what happened --
/// each by id and name, with its share -- to go to one, or, if [canTag],
/// to tag another with it. Gives what was chosen; null if it's dismissed.
Future<TaggedEventsChoice?> showTaggedEventsSheet(
  BuildContext context, {
  required String title,
  required List<(String, String)> tagged,
  bool canTag = true,
}) => showModalBottomSheet<TaggedEventsChoice>(
  context: context,
  showDragHandle: true,
  builder: (context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Events tagged with “$title”',
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (tagged.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'No events tagged',
                style: TextStyle(color: theme.hintColor),
              ),
            ),
          for (final (id, name) in tagged)
            ListTile(
              leading: const Icon(Icons.event),
              title: Text(name),
              onTap: () => Navigator.of(context).pop(GoToTaggedEvent(id)),
            ),
          if (canTag)
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Tag another event…'),
              subtitle: const Text(
                'An event in what happened, as work on this goal',
              ),
              onTap: () => Navigator.of(context).pop(const TagAnotherEvent()),
            ),
        ],
      ),
    );
  },
);

/// Picks one of [events] -- each by id and name -- to tag with a goal,
/// under [title]. Gives its id; null if it's dismissed.
Future<String?> showPickEventSheet(
  BuildContext context, {
  required String title,
  required List<(String, String)> events,
}) => showModalBottomSheet<String>(
  context: context,
  showDragHandle: true,
  builder: (context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'No event in what happened can be tagged with it: none '
                'started before it closed, or all are tagged already.',
                style: TextStyle(color: theme.hintColor),
              ),
            ),
          for (final (id, name) in events)
            ListTile(
              leading: const Icon(Icons.event),
              title: Text(name),
              onTap: () => Navigator.of(context).pop(id),
            ),
        ],
      ),
    );
  },
);

/// What the user said is to become of a goal change, from
/// [showGoalChangeSheet].
sealed class GoalChangeChoice {
  const GoalChangeChoice();
}

/// Make it now, as one change of the goal.
final class ApplyGoalChange extends GoalChangeChoice {
  const ApplyGoalChange();
}

/// Leave the goal alone.
final class DropGoalChange extends GoalChangeChoice {
  const DropGoalChange();
}

/// Keep it in the proposal, marking the goal [status] -- missed and
/// tried again by [retryDeadline], if given, made to fit as [retryFit]
/// says.
final class ChangeGoalChange extends GoalChangeChoice {
  const ChangeGoalChange(this.status, {this.retryDeadline, this.retryFit});
  final String status;
  final String? retryDeadline;
  final DeadlineFit? retryFit;
}

/// Put it back as Claude proposed it.
final class PutBackGoalChange extends GoalChangeChoice {
  const PutBackGoalChange();
}

/// Leave a note for Claude about it.
final class AskAboutGoalChange extends GoalChangeChoice {
  const AskAboutGoalChange();
}

/// Asks what's to become of [change]: applied now; dropped, the goal left
/// alone; or changed, to mark the goal done, missed -- tried again by a
/// day picked -- or obsolete. Once it's [settled], it can be put back as
/// Claude proposed it ([claudes], if Claude proposed one). Either way, it
/// can be asked about, in a note for Claude. [now] is for the retry's
/// date picker, and [goals] for asking what to do about a retry due
/// after its parent ([settleDeadline]).
Future<GoalChangeChoice?> showGoalChangeSheet(
  BuildContext context,
  ProposalGoalChange change, {
  GoalChangeSettled? settled,
  ProposalGoalChange? claudes,
  List<String> from = const [],
  List<Goal> goals = const [],
  DateTime Function() now = DateTime.now,
}) => showModalBottomSheet<GoalChangeChoice>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // Changed -- Claude's or one of the user's own -- it can still be
    // settled otherwise: dated again, applied or dropped.
    final pending = settled == null || settled.use == GoalChangeUse.change;
    final proposes =
        'Proposed: ${goalChangeLabel(context, change.status, change.retryDeadline, change.retryFit)}'
        '${switch (change.at) {
          final at? => ', ${_time(context, at)}',
          null => '',
        }}';
    Future<void> retry() async {
      Future<String?> pick(String? deadline) =>
          pickRetryDeadline(context, today: now(), deadline: deadline);
      var deadline = await pick(change.retryDeadline);
      if (deadline == null || !context.mounted) return;
      DeadlineFit? fit;
      // Without the goal to look at, the server has the say.
      if (GoalTree(goals)[change.goalId] case final goal?) {
        final settled = await settleDeadline(
          context,
          goal,
          deadline,
          goals: goals,
          now: now,
          again: pick,
          // A proposal changes goals there are; it makes none here.
          canMake: false,
        );
        if (settled == null || !context.mounted) return;
        (deadline: deadline, :fit) = settled;
      }
      Navigator.of(
        context,
      ).pop(ChangeGoalChange('missed', retryDeadline: deadline, retryFit: fit));
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              'Goal: ${change.name}',
              style: theme.textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              [
                if (change.path.isNotEmpty) change.path.join(' › '),
                if (from.isNotEmpty) 'From the ${from.join(', ')}',
                if (settled?.use != GoalChangeUse.drop) proposes,
                goalChangeState(settled),
              ].join('\n'),
              style: muted,
            ),
          ),
          if (pending) ...[
            ListTile(
              leading: const Icon(Icons.play_arrow_outlined),
              title: const Text('Apply it now'),
              subtitle: const Text(
                'As one change of the goal. It stays, whatever becomes of '
                'the proposal.',
              ),
              onTap: () => Navigator.of(context).pop(const ApplyGoalChange()),
            ),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Drop it'),
              subtitle: const Text('Leave the goal alone'),
              onTap: () => Navigator.of(context).pop(const DropGoalChange()),
            ),
            // One of the user's own has nothing of Claude's to go back to.
            if (settled != null && claudes != null)
              ListTile(
                leading: const Icon(Icons.undo),
                title: const Text('Put it back as Claude proposed it'),
                subtitle: Text(
                  goalChangeLabel(
                    context,
                    claudes.status,
                    claudes.retryDeadline,
                  ),
                ),
                onTap: () =>
                    Navigator.of(context).pop(const PutBackGoalChange()),
              ),
          ] else if (settled.use == GoalChangeUse.drop)
            ListTile(
              leading: const Icon(Icons.undo),
              title: const Text('Put it back as Claude proposed it'),
              subtitle: const Text('To settle later'),
              onTap: () => Navigator.of(context).pop(const PutBackGoalChange()),
            ),
          ListTile(
            leading: const Icon(Icons.add_comment_outlined),
            title: const Text('Ask Claude about it'),
            subtitle: const Text('Leave a note for Claude about this goal'),
            onTap: () => Navigator.of(context).pop(const AskAboutGoalChange()),
          ),
          if (pending) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text('Or change it to', style: theme.textTheme.titleSmall),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text(
                'Kept in the proposal as yours, made when it’s confirmed.',
                style: muted,
              ),
            ),
            for (final status in goalChangeStatuses)
              if (status != change.status || change.retryDeadline != null)
                ListTile(
                  leading: Icon(goalChangeIcon(status)),
                  title: Text(goalStatuses[status]!),
                  onTap: () =>
                      Navigator.of(context).pop(ChangeGoalChange(status)),
                ),
            ListTile(
              leading: const Icon(Icons.replay),
              title: const Text('Missed, try again by…'),
              subtitle: const Text(
                'The goal stays open, due by the day you pick; its history '
                'keeps the deadline it missed.',
              ),
              onTap: retry,
            ),
          ],
        ],
      ),
    );
  },
);

/// The badge of a point of Claude's recap of [kind].
IconData recapIcon(RecapKind kind) => switch (kind) {
  RecapKind.overview => Icons.notes,
  RecapKind.did => Icons.check,
  RecapKind.unsure => Icons.question_mark,
};

/// The badge's colors for a point of Claude's recap of [kind] -- null for
/// the primary color: what it's unsure of stands out.
({Color background, Color foreground})? recapBadge(
  ColorScheme colors,
  RecapKind kind,
) => switch (kind) {
  RecapKind.unsure => (
    background: colors.tertiary,
    foreground: colors.onTertiary,
  ),
  RecapKind.overview => (
    background: colors.secondary,
    foreground: colors.onSecondary,
  ),
  RecapKind.did => null,
};

/// One point of Claude's recap -- the [index]th of [count] -- its text, a
/// line or two of it, and what it's [about]: the events and notes it
/// names. [changed] when the user's edits since have changed one of them;
/// what came of the user's [answers] to it.
/// Tapping it calls [onOpen], to read all of it; with
/// buttons to go to the point before it ([onPrevious]) and after it
/// ([onNext]).
class ProposalRecapStrip extends StatelessWidget {
  const ProposalRecapStrip({
    super.key,
    required this.point,
    required this.index,
    required this.count,
    this.about = const [],
    this.changed = false,
    this.answers = const [],
    this.onOpen,
    this.onPrevious,
    this.onNext,
  });

  final RecapPoint point;

  /// The user's notes for Claude answering it.
  final List<ProposalFeedback> answers;
  final int index;
  final int count;
  final List<String> about;
  final bool changed;
  final VoidCallback? onOpen;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _DetailRow(
      badge: recapIcon(point.kind),
      badgeColor: recapBadge(colors, point.kind),
      what: 'point',
      index: index,
      count: count,
      title: recapSpan(
        point.text,
        codeBackground: colors.surfaceContainerHighest,
      ),
      says: [
        if (about.isNotEmpty) about.join(', '),
        if (changed) 'you’ve changed it since',
        if (answers.any((a) => a.open))
          'you answered: waiting for Claude'
        else if (answers.isNotEmpty)
          'you answered: Claude replied',
      ].join(' · '),
      saysColor: changed || answers.isNotEmpty
          ? colors.secondary
          : colors.onSurfaceVariant,
      onPrevious: onPrevious,
      onNext: onNext,
      onTap: onOpen,
    );
  }
}

/// What Claude's recap sheet was closed to do.
sealed class RecapAction {
  const RecapAction();
}

/// Go to the [index]th point, and to [eventId], [noteId] or the goal
/// change [goalId] of it -- or, with none, the first it names.
final class GoToRecapPoint extends RecapAction {
  const GoToRecapPoint(this.index, {this.eventId, this.noteId, this.goalId});
  final int index;
  final String? eventId;
  final String? noteId;
  final String? goalId;
}

/// Leave a note for Claude about [point].
final class AskAboutRecapPoint extends RecapAction {
  const AskAboutRecapPoint(this.point);
  final RecapPoint point;
}

/// Shows all of Claude's [recap]: its overview, what it did and what it's
/// unsure of, each point in full with a chip for each event ([events], by
/// id or key), note ([notes], by id) and goal change ([goals], by goal
/// id) it names, to go to. Those the
/// user's edits [changed] since are marked, and if the proposal's
/// [revision] is past the recap's, it says so. A point Claude is unsure of
/// can be answered, in a note for Claude, unless [canAsk] is false; the
/// user's answers to each ([answersTo]) show under it, and the [others]
/// notes for Claude -- [about] naming what they're about, by event or note
/// id -- after them all.
Future<RecapAction?> showRecapSheet(
  BuildContext context,
  ProposalRecap recap, {
  int? revision,
  Map<String, String> events = const {},
  Map<String, String> notes = const {},
  Map<String, String> goals = const {},
  Set<String> changed = const {},
  bool canAsk = true,
  List<ProposalFeedback> Function(RecapPoint point)? answersTo,
  List<ProposalFeedback> others = const [],
  Map<String, String> about = const {},
}) => showModalBottomSheet<RecapAction>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.7,
    maxChildSize: 0.95,
    builder: (context, scroll) {
      final theme = Theme.of(context);
      final muted = theme.colorScheme.onSurfaceVariant;
      final points = recap.points;
      Widget heading(String title, {String? none}) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(
          children: [
            Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
            if (none != null)
              Text(
                none,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
          ],
        ),
      );
      Widget card(int i) {
        final point = points[i];
        return _RecapPointCard(
          point: point,
          answers: answersTo?.call(point) ?? const [],
          events: events,
          notes: notes,
          goals: goals,
          changed: point.eventIds.any(changed.contains),
          onGoTo: ({String? eventId, String? noteId, String? goalId}) =>
              Navigator.of(context).pop(
                GoToRecapPoint(
                  i,
                  eventId: eventId,
                  noteId: noteId,
                  goalId: goalId,
                ),
              ),
          onAsk: canAsk && point.kind == RecapKind.unsure
              ? () => Navigator.of(context).pop(AskAboutRecapPoint(point))
              : null,
        );
      }

      Iterable<int> of(RecapKind kind) => [
        for (final (i, p) in points.indexed)
          if (p.kind == kind) i,
      ];
      return ListView(
        controller: scroll,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Claude’s recap', style: theme.textTheme.titleMedium),
          ),
          if (recap.revision case final r?
              when revision != null && r < revision)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
              child: Text(
                'Written for revision $r: your edits since may have changed '
                'what it says.',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ),
          for (final i in of(RecapKind.overview)) card(i),
          heading('What Claude did'),
          for (final i in of(RecapKind.did)) card(i),
          heading(
            'What Claude isn’t sure of',
            none: recap.unsure.isEmpty ? 'Nothing' : null,
          ),
          for (final i in of(RecapKind.unsure)) card(i),
          if (others.isNotEmpty) ...[
            heading('Notes for Claude'),
            for (final note in others)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _NoteCard(
                  note: note,
                  about: about[note.eventId] ?? about[note.noteId],
                ),
              ),
          ],
        ],
      );
    },
  ),
);

/// One point of Claude's recap, in full, in [showRecapSheet]: its text,
/// then a chip for each event and note it names, which goes to it
/// ([onGoTo]); for one it's unsure of, a chip to answer it ([onAsk]),
/// and the user's [answers] to it, each with Claude's reply.
class _RecapPointCard extends StatelessWidget {
  const _RecapPointCard({
    required this.point,
    required this.events,
    required this.notes,
    required this.changed,
    required this.onGoTo,
    this.goals = const {},
    this.answers = const [],
    this.onAsk,
  });

  final RecapPoint point;
  final List<ProposalFeedback> answers;
  final Map<String, String> events;
  final Map<String, String> notes;

  /// The goal changes it may name, by goal id, as the goal's called.
  final Map<String, String> goals;
  final bool changed;
  final void Function({String? eventId, String? noteId, String? goalId}) onGoTo;
  final VoidCallback? onAsk;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final badge = recapBadge(colors, point.kind);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(
              color: badge?.background ?? colors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              recapIcon(point.kind),
              size: 14,
              color: badge?.foreground ?? colors.onPrimary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RecapMarkdown(point.text),
                if (changed)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'You’ve changed what it’s about since',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.secondary,
                      ),
                    ),
                  ),
                for (final answer in answers)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          answer.open
                              ? 'You answered · waiting for Claude'
                              : 'You answered',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: answer.open
                                ? colors.secondary
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        Text(answer.body),
                        if (answer.reply case final reply?) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Claude',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(reply),
                        ],
                      ],
                    ),
                  ),
                if (point.eventIds.isNotEmpty ||
                    point.noteIds.isNotEmpty ||
                    point.goalIds.isNotEmpty ||
                    onAsk != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final id in point.eventIds)
                          ActionChip(
                            avatar: const Icon(Icons.event, size: 16),
                            label: Text(
                              events[id] ?? 'An event no longer in it',
                            ),
                            visualDensity: VisualDensity.compact,
                            onPressed: events.containsKey(id)
                                ? () => onGoTo(eventId: id)
                                : null,
                          ),
                        for (final id in point.noteIds)
                          ActionChip(
                            avatar: const Icon(
                              Icons.sticky_note_2_outlined,
                              size: 16,
                            ),
                            label: Text(notes[id] ?? 'A note no longer in it'),
                            visualDensity: VisualDensity.compact,
                            onPressed: notes.containsKey(id)
                                ? () => onGoTo(noteId: id)
                                : null,
                          ),
                        for (final id in point.goalIds)
                          ActionChip(
                            avatar: const Icon(Icons.flag_outlined, size: 16),
                            label: Text(
                              goals[id] ?? 'A goal change no longer in it',
                            ),
                            visualDensity: VisualDensity.compact,
                            onPressed: goals.containsKey(id)
                                ? () => onGoTo(goalId: id)
                                : null,
                          ),
                        if (onAsk != null)
                          ActionChip(
                            avatar: const Icon(
                              Icons.add_comment_outlined,
                              size: 16,
                            ),
                            label: const Text('Answer Claude'),
                            visualDensity: VisualDensity.compact,
                            onPressed: onAsk,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How an addition was [settled], in words: still to settle, made now,
/// one already there ([settledAs]), or dropped.
String additionState(AdditionSettled? settled, String? settledAs) =>
    switch (settled?.use) {
      null => 'To settle: made when it’s confirmed',
      AdditionUse.create => 'Made now · you',
      AdditionUse.existing =>
        'Already here: ${settledAs ?? settled!.id ?? 'one there'} · you',
      AdditionUse.drop => 'Dropped: not real · you',
    };

/// What the user said is to become of an addition, from
/// [showAdditionSheet].
sealed class AdditionChoice {
  const AdditionChoice();
}

/// Make a person, location or action now, in its quick sheet: with every
/// field it has there, starting as Claude has it.
final class MakeAddition extends AdditionChoice {
  const MakeAddition();
}

/// Make a goal now, titled [name]; active and due by [deadline], if given.
final class CreateAddition extends AdditionChoice {
  const CreateAddition(this.name, this.detail, {this.deadline});
  final String name;
  final String? detail;
  final String? deadline;
}

/// That making a goal also makes the new people it names, [names]: null
/// with none.
String? alsoMakesLabel(List<String> names) =>
    names.isEmpty ? null : 'Also makes ${names.join(', ')}';

/// Asks when the new goal [addition] is due -- its deadline, if Claude
/// gave one, to start with -- to make it now, active: null if dismissed.
/// [alsoMakes] names the new people made with it.
Future<CreateAddition?> activateGoal(
  BuildContext context,
  ProposalAddition addition, {
  List<String> alsoMakes = const [],
  DateTime Function() now = DateTime.now,
}) async {
  final today = now();
  final given = deadlineEnd(addition.deadline);
  final picked = await pickDeadline(
    context,
    helpText: ['Due by', ?alsoMakesLabel(alsoMakes)].join(' · '),
    deadline: given == null || given.isBefore(today) ? null : addition.deadline,
    initialDate: today,
    firstDate: DateTime(today.year, today.month, today.day),
    lastDate: DateTime(today.year + 20),
  );
  if (picked == null) return null;
  return CreateAddition(addition.name, null, deadline: picked);
}

/// It's [id], already there.
final class UseExisting extends AdditionChoice {
  const UseExisting(this.id);
  final String id;
}

/// It's not real.
final class DropAddition extends AdditionChoice {
  const DropAddition();
}

/// Put it back as Claude proposed it, to settle later.
final class UnsettleAddition extends AdditionChoice {
  const UnsettleAddition();
}

/// Leave a note for Claude about it.
final class AskAboutAddition extends AdditionChoice {
  const AskAboutAddition();
}

/// Asks what's to become of [addition]: made now, as Claude has it or
/// corrected; one already there, of [existing] (by id, with its name and
/// what tells it apart), searched by name; or dropped. Once it's
/// [settled], it can be put back as Claude proposed it. Either way, it can
/// be asked about, in a note for Claude. [alsoMakes] names the new people
/// made with it, if it's a goal made now.
Future<AdditionChoice?> showAdditionSheet(
  BuildContext context,
  ProposalAddition addition, {
  AdditionSettled? settled,
  String? settledAs,
  List<({String id, String name, String? detail})> existing = const [],
  List<String> alsoMakes = const [],
}) => showModalBottomSheet<AdditionChoice>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => _AdditionSheet(
    addition: addition,
    settled: settled,
    settledAs: settledAs,
    existing: existing,
    alsoMakes: alsoMakes,
  ),
);

class _AdditionSheet extends StatefulWidget {
  const _AdditionSheet({
    required this.addition,
    required this.settled,
    required this.settledAs,
    required this.existing,
    required this.alsoMakes,
  });

  final ProposalAddition addition;
  final AdditionSettled? settled;
  final String? settledAs;
  final List<({String id, String name, String? detail})> existing;
  final List<String> alsoMakes;

  @override
  State<_AdditionSheet> createState() => _AdditionSheetState();
}

class _AdditionSheetState extends State<_AdditionSheet> {
  late final _search = TextEditingController(text: widget.addition.name);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// [widget.existing] that match the search, best first: named with it,
  /// then naming any word of it.
  List<({String id, String name, String? detail})> get _matches {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return widget.existing;
    final words = query.split(RegExp(r'\s+'));
    int score(String name) {
      final n = name.toLowerCase();
      if (n.startsWith(query)) return 0;
      if (n.contains(query)) return 1;
      if (words.any(n.contains)) return 2;
      return 3;
    }

    return [
      for (final e in widget.existing)
        if (score(e.name) < 3) e,
    ]..sort((a, b) => score(a.name).compareTo(score(b.name)));
  }

  Future<void> _create() async {
    final a = widget.addition;
    // A person, location or action in its quick sheet, with room for its
    // other fields.
    if (a.kind != AdditionKind.goal) {
      Navigator.of(context).pop(const MakeAddition());
      return;
    }
    final made = await showDialog<CreateAddition>(
      context: context,
      builder: (context) => _CreateAdditionDialog(addition: a),
    );
    if (made != null && mounted) Navigator.of(context).pop(made);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = widget.addition;
    final kind = a.kind.label.toLowerCase();
    final settled = widget.settled;
    final matches = _matches;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              'New $kind: ${a.name}',
              style: theme.textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              [?a.detail, additionState(settled, widget.settledAs)].join('\n'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (settled == null) ...[
            if (a.kind == AdditionKind.goal)
              ListTile(
                leading: const Icon(Icons.play_arrow_outlined),
                title: const Text('Make it an active goal'),
                subtitle: Text(
                  [
                    'Now, due when you say.',
                    if (alsoMakesLabel(widget.alsoMakes) case final also?)
                      '$also.',
                  ].join(' '),
                ),
                onTap: () async {
                  final made = await activateGoal(
                    context,
                    a,
                    alsoMakes: widget.alsoMakes,
                  );
                  if (made != null && context.mounted) {
                    Navigator.of(context).pop(made);
                  }
                },
              ),
            ListTile(
              leading: Icon(additionIcon(a.kind)),
              title: Text(
                a.kind == AdditionKind.goal
                    ? 'Make it now, inactive'
                    : 'Make it now',
              ),
              subtitle: Text(
                [
                  'As Claude has it, or corrected. It stays, whatever becomes '
                      'of the proposal.',
                  if (alsoMakesLabel(widget.alsoMakes) case final also?)
                    '$also.',
                ].join(' '),
              ),
              onTap: _create,
            ),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Drop it'),
              subtitle: Text(
                a.kind == AdditionKind.goal
                    ? 'Not wanted: don’t make it'
                    : 'Not real: take it out of every event',
              ),
              onTap: () => Navigator.of(context).pop(const DropAddition()),
            ),
          ] else
            ListTile(
              leading: const Icon(Icons.undo),
              title: const Text('Put it back as Claude proposed it'),
              subtitle: const Text('To settle later'),
              onTap: () => Navigator.of(context).pop(const UnsettleAddition()),
            ),
          ListTile(
            leading: const Icon(Icons.add_comment_outlined),
            title: const Text('Ask Claude about it'),
            subtitle: Text('Leave a note for Claude about this $kind'),
            onTap: () => Navigator.of(context).pop(const AskAboutAddition()),
          ),
          if (settled == null && widget.existing.isNotEmpty) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                'Or it’s one already here',
                style: theme.textTheme.titleSmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Find a $kind',
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            if (matches.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('None by that name.'),
              ),
            for (final e in matches.take(30))
              ListTile(
                dense: true,
                title: Text(e.name),
                subtitle: e.detail == null ? null : Text(e.detail!),
                onTap: () => Navigator.of(context).pop(UseExisting(e.id)),
              ),
          ],
        ],
      ),
    );
  }
}

/// Asks what a new goal [addition] is to be titled, as Claude has it to
/// start with.
class _CreateAdditionDialog extends StatefulWidget {
  const _CreateAdditionDialog({required this.addition});

  final ProposalAddition addition;

  @override
  State<_CreateAdditionDialog> createState() => _CreateAdditionDialogState();
}

class _CreateAdditionDialogState extends State<_CreateAdditionDialog> {
  late final _name = TextEditingController(text: widget.addition.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = _name.text.trim();
    final done = title.isEmpty
        ? null
        : () => Navigator.of(context).pop(CreateAddition(title, null));
    return SaveHotkey(
      onSave: done,
      child: AlertDialog(
        title: const Text('Make the goal now'),
        content: SizedBox(
          width: 400,
          child: FieldHotkey(
            'T',
            child: TextField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Title'),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: done, child: const Text('Make it')),
        ],
      ),
    );
  }
}

/// The icon for a new [kind] of thing.
IconData additionIcon(AdditionKind kind) => switch (kind) {
  AdditionKind.person => Icons.person_add_alt,
  AdditionKind.action => Icons.add_task,
  AdditionKind.location => Icons.add_location_alt,
  AdditionKind.goal => Icons.flag_outlined,
};

/// What there is to look at in a proposal, under its bar: Claude's
/// [recap] of it (of [recapCount] points, [unsureCount] unsure), its [notes],
/// how many of its cancels count against follow-through ([cancels], of
/// [cancelCount]), and what it [adds] -- each a page, under its title,
/// swiped or tapped between. Its chevron folds it away
/// ([onCollapsed]); [onPage] hears which page it's turned to. A page with
/// nothing on it is left out.
class ProposalDetails extends StatelessWidget {
  const ProposalDetails({
    super.key,
    this.recap,
    this.recapCount = 0,
    this.unsureCount = 0,
    this.waitingCount = 0,
    this.notes,
    this.noteCount = 0,
    this.cancels,
    this.cancelCount = 0,
    this.counting = 0,
    this.adds,
    this.addCount = 0,
    this.goals,
    this.goalCount = 0,
    this.stories,
    this.storyCount = 0,
    this.facts,
    this.factCount = 0,
    this.collapsed = false,
    this.onCollapsed,
    this.initialPage = 0,
    this.onPage,
  });

  final Widget? recap;
  final int recapCount;
  final int unsureCount;

  /// How many notes for Claude are waiting for its answer.
  final int waitingCount;
  final Widget? notes;
  final int noteCount;
  final Widget? cancels;
  final int cancelCount;

  /// How many of the cancels count against follow-through.
  final int counting;
  final Widget? adds;
  final int addCount;

  /// The changes it makes to goals there are, one at a time.
  final Widget? goals;
  final int goalCount;

  /// The stories of traits done well it adds, and the trait fact
  /// summaries it rewrites, one at a time.
  final Widget? stories;
  final int storyCount;
  final Widget? facts;
  final int factCount;
  final bool collapsed;
  final ValueChanged<bool>? onCollapsed;

  /// Which of [ProposalDetailPage]'s to open on.
  final int initialPage;
  final ValueChanged<ProposalDetailPage>? onPage;

  /// The pages it has, in order.
  List<ProposalDetailPage> get pages => [
    for (final page in ProposalDetailPage.values)
      if (switch (page) {
            ProposalDetailPage.claude => recap,
            ProposalDetailPage.notes => notes,
            ProposalDetailPage.followThrough => cancels,
            ProposalDetailPage.added => adds,
            ProposalDetailPage.goals => goals,
            ProposalDetailPage.stories => stories,
            ProposalDetailPage.facts => facts,
          } !=
          null)
        page,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pages = this.pages;
    if (pages.isEmpty) return const SizedBox.shrink();
    return TimeSummary(
      // Started again when what it has changes.
      key: ValueKey(pages.map((p) => p.name).join(',')),
      color: Color.alphaBlend(
        reviewColors(colors).tint,
        colors.surfaceContainerLow,
      ),
      showLabel: 'Show what to review: notes, goals, additions and more',
      hideLabel: 'Hide what to review',
      collapsed: collapsed,
      onCollapsed: onCollapsed,
      initialPage: initialPage.clamp(0, pages.length - 1),
      onPage: onPage == null ? null : (i) => onPage!(pages[i]),
      titles: [
        for (final page in pages)
          switch (page) {
            ProposalDetailPage.claude => switch ([
              if (waitingCount > 0) '$waitingCount waiting',
              if (unsureCount > 0) '$unsureCount unsure',
            ]) {
              final said when said.isNotEmpty => 'Claude (${said.join(' · ')})',
              _ => 'Claude ($recapCount)',
            },
            ProposalDetailPage.notes => 'Notes ($noteCount)',
            ProposalDetailPage.followThrough =>
              'Follow-through ($counting of $cancelCount)',
            ProposalDetailPage.added => 'Added ($addCount)',
            ProposalDetailPage.goals => 'Goals ($goalCount)',
            ProposalDetailPage.stories => 'Stories ($storyCount)',
            ProposalDetailPage.facts => 'Facts ($factCount)',
          },
      ],
      pages: [
        for (final page in pages)
          switch (page) {
            ProposalDetailPage.claude => recap!,
            ProposalDetailPage.notes => notes!,
            ProposalDetailPage.followThrough => cancels!,
            ProposalDetailPage.added => adds!,
            ProposalDetailPage.goals => goals!,
            ProposalDetailPage.stories => stories!,
            ProposalDetailPage.facts => facts!,
          },
      ],
    );
  }
}

/// A page of [ProposalDetails].
/// The pages of [ProposalDetails], in the order they're shown: what's
/// most often checked first, follow-through last.
enum ProposalDetailPage {
  notes,
  goals,
  added,
  stories,
  claude,
  facts,
  followThrough,
}

/// What the user said a note is for, from [showNoteUseSheet].
sealed class NoteUseChoice {
  const NoteUseChoice();
}

/// Add the note to [eventId], or, without one, to the event it falls
/// within.
final class AnnotateNote extends NoteUseChoice {
  const AnnotateNote([this.eventId]);
  final String? eventId;
}

/// Leave the note out.
final class IgnoreNote extends NoteUseChoice {
  const IgnoreNote();
}

/// Put the note back as Claude had it.
final class NoteAsClaudeHadIt extends NoteUseChoice {
  const NoteAsClaudeHadIt();
}

/// Leave a note for Claude about it.
final class AskClaudeAboutNote extends NoteUseChoice {
  const AskClaudeAboutNote();
}

/// Asks what [note] is for: added to the event it falls within, or whose
/// edge it sets -- [fallsIn], if there's one -- or to another of [events] (by id or key,
/// with their names: those of its day), left out, put back as Claude had
/// it (once the user's said what it's for), or asked about, in a note for
/// Claude.
Future<NoteUseChoice?> showNoteUseSheet(
  BuildContext context,
  ProposalNote note, {
  Map<String, String> events = const {},
  String? fallsIn,
}) => showModalBottomSheet<NoteUseChoice>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(note.time.toLocal()));
    Widget current(bool selected) => selected
        ? Icon(Icons.check, color: colors.primary)
        : const SizedBox(width: 24);
    final annotatedHere =
        note.use == NoteUse.annotates &&
        (note.eventId == null || note.eventId == fallsIn);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              "What's this note for?",
              style: theme.textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              '$time  ${note.text ?? '(no text)'}\n'
              '${noteFate(note, events: events)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          ListTile(
            leading: Icon(ReviewNoteKind.annotated.icon),
            title: Text(switch (events[fallsIn]) {
              final name? => 'Add it to “$name”',
              null => 'Add it where it falls',
            }),
            subtitle: Text(
              note.edgeOf != null && note.edgeOf == fallsIn
                  ? 'The event whose start or end it sets'
                  : 'The event it falls within',
            ),
            trailing: current(annotatedHere),
            onTap: () => Navigator.of(context).pop(const AnnotateNote()),
          ),
          ListTile(
            leading: Icon(ReviewNoteKind.ignored.icon),
            title: const Text('Leave it out'),
            subtitle: Text(
              note.edgeOf == null
                  ? 'Add it to no event'
                  : 'Add it to no event; it still sets the edge',
            ),
            trailing: current(note.use == NoteUse.ignored),
            onTap: () => Navigator.of(context).pop(const IgnoreNote()),
          ),
          if (note.decidedBy == DecidedBy.user)
            ListTile(
              leading: const Icon(Icons.undo),
              title: const Text('Put it back as Claude had it'),
              onTap: () => Navigator.of(context).pop(const NoteAsClaudeHadIt()),
            ),
          ListTile(
            leading: const Icon(Icons.add_comment_outlined),
            title: const Text('Ask Claude about it'),
            subtitle: const Text('Leave a note for Claude about this note'),
            onTap: () => Navigator.of(context).pop(const AskClaudeAboutNote()),
          ),
          if (events.keys.any((id) => id != fallsIn)) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(
                'Or add it to another event',
                style: theme.textTheme.titleSmall,
              ),
            ),
            for (final MapEntry(key: id, value: name) in events.entries)
              if (id != fallsIn)
                ListTile(
                  dense: true,
                  leading: const SizedBox(width: 24),
                  title: Text(name),
                  trailing: current(
                    note.use == NoteUse.annotates && note.eventId == id,
                  ),
                  onTap: () => Navigator.of(context).pop(AnnotateNote(id)),
                ),
          ],
        ],
      ),
    );
  },
);

/// What the user did from [showCancelledDialog], that closes it.
sealed class CancelledChoice {
  const CancelledChoice();
}

/// Put it back as planned.
final class PutBack extends CancelledChoice {
  const PutBack();
}

/// Leave a note for Claude about it.
final class AskAboutCancel extends CancelledChoice {
  const AskAboutCancel();
}

/// Shows [event], which the proposal says didn't happen -- cancelled,
/// covered by the layer, or merged into another -- when it was, who said
/// so (or what covered it), and, cancelled or covered,
/// whether that counts against follow-through, and against whom, in full.
/// Its switch says otherwise with [setCounts], staying open to show what
/// that came to -- the event as it is now -- or why it couldn't. It can be
/// put back as planned -- not one covered, which the layer over it
/// decides -- or asked about in a note for Claude.
Future<CancelledChoice?> showCancelledDialog(
  BuildContext context,
  ProposalEvent event, {
  Future<ProposalEvent?> Function(bool counts)? setCounts,
}) => showDialog<CancelledChoice>(
  context: context,
  builder: (context) => _CancelledDialog(event: event, setCounts: setCounts),
);

class _CancelledDialog extends StatefulWidget {
  const _CancelledDialog({required this.event, this.setCounts});

  final ProposalEvent event;
  final Future<ProposalEvent?> Function(bool counts)? setCounts;

  @override
  State<_CancelledDialog> createState() => _CancelledDialogState();
}

class _CancelledDialogState extends State<_CancelledDialog> {
  /// The event as it is now: after the switch, as the proposal has it.
  late ProposalEvent _event = widget.event;
  bool _saving = false;

  Future<void> _setCounts(bool counts) async {
    final setCounts = widget.setCounts;
    if (setCounts == null) return;
    setState(() => _saving = true);
    try {
      final now = await setCounts(counts);
      if (!mounted) return;
      setState(() {
        _event = now ?? _event;
        _saving = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      await showErrorSheet(
        context,
        title: "Couldn't change it",
        error: e,
        onRetry: () => _setCounts(counts),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final event = _event;
    final name = switch (event.summary) {
      final s? when s.isNotEmpty => '“$s”',
      _ => 'This event',
    };
    final merged = event.status == ProposalEventStatus.merged;
    final counts = event.countsAgainstFollowThrough ?? true;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final done = _saving ? null : () => Navigator.of(context).pop();
    return SaveHotkey(
      onSave: done,
      child: AlertDialog(
        title: Text("$name didn't happen"),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_time(context, event.start)} – ${_time(context, event.end)}'
                ' · ${merged
                    ? 'Merged into another event'
                    : event.covered
                    ? 'Covered by ${event.impliedByName}'
                    : 'Cancelled'}'
                '${switch (event.decidedBy) {
                  DecidedBy.claude => ' by Claude',
                  DecidedBy.user => ' by you',
                  null => '',
                }}',
                style: small,
              ),
              if (!merged) ...[
                const SizedBox(height: 16),
                FieldHotkey(
                  'F',
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Counts against follow-through'),
                    subtitle: Text(
                      counts
                          ? 'A commitment dropped'
                          : 'A change of plan: no one’s follow-through',
                    ),
                    secondary: _saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : null,
                    value: counts,
                    onChanged: _saving || widget.setCounts == null
                        ? null
                        : _setCounts,
                  ),
                ),
                if (counts) ...[
                  const SizedBox(height: 4),
                  Text(
                    event.followThrough.isEmpty
                        ? 'No one’s follow-through tracks it.'
                        : 'It counts against:',
                    style: theme.textTheme.titleSmall,
                  ),
                  for (final who in event.followThrough)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 18,
                            color: colors.error,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(who)),
                        ],
                      ),
                    ),
                ],
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving
                ? null
                : () => Navigator.of(context).pop(const AskAboutCancel()),
            child: const Text('Note for Claude'),
          ),
          // Covered, it's the layer over it that's to change.
          if (!event.covered)
            TextButton(
              onPressed: _saving
                  ? null
                  : () => Navigator.of(context).pop(const PutBack()),
              child: const Text('Put it back'),
            ),
          FilledButton(onPressed: done, child: const Text('Done')),
        ],
      ),
    );
  }
}

/// Shows the trait fact summaries [proposal] rewrites: each person's
/// (named from [personNames]) fact (from [factNames], by "trait id/fact
/// id"), the summary as it would be, and as it is now -- or, with
/// [only], just that one. They're applied with it; to change one, leave
/// Claude a note.
Future<void> showFactSummariesSheet(
  BuildContext context,
  Proposal proposal, {
  Map<String, String> personNames = const {},
  Map<String, String> factNames = const {},
  ProposedSummary? only,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text('Facts it rewrites', style: theme.textTheme.titleMedium),
          Text(
            "Each one's whole summary as it would be once it's confirmed, "
            'beside what it is now. The events whose notes showed each '
            'change log it. To change one, leave Claude a note.',
            style: muted,
          ),
          for (final s
              in [?only] + (only == null ? proposal.factSummaries : []))
            Card.outlined(
              margin: const EdgeInsets.only(top: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${personNames[s.personId] ?? s.personId} · '
                      '${factNames[s.fact] ?? s.fact}',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    Text('Would be', style: theme.textTheme.labelMedium),
                    Text(s.summary.isEmpty ? '(empty)' : s.summary),
                    const SizedBox(height: 6),
                    Text('Now', style: theme.textTheme.labelMedium),
                    Text(s.previous ?? 'Nothing yet', style: muted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  },
);

/// The chip by a proposal's window counting the things Claude's unsure
/// of: tapped, it goes to the first.
class _UnsureChip extends StatelessWidget {
  const _UnsureChip({required this.count, this.onTap});

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'Claude is unsure of $count thing${count == 1 ? '' : 's'}',
      child: Material(
        color: colors.tertiaryContainer,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.help_outline,
                  size: 14,
                  color: colors.onTertiaryContainer,
                ),
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.onTertiaryContainer),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A story of a trait done well the proposal adds -- the [index]th of
/// [count]: its [trait]'s name, by its [icon] if it has one, who did it
/// and what, and the event it's at, if any. Tapping it, or its pencil,
/// calls [onChange]; its other button, [onDrop]; with buttons to go to
/// the one before it ([onPrevious]) and after it ([onNext]).
class ProposalStoryStrip extends StatelessWidget {
  const ProposalStoryStrip({
    super.key,
    required this.trait,
    required this.who,
    required this.what,
    required this.index,
    required this.count,
    this.icon,
    this.event,
    this.yours = false,
    this.onChange,
    this.onDrop,
    this.onPrevious,
    this.onNext,
  });

  final String trait;
  final Widget? icon;
  final String who;
  final String what;
  final String? event;
  final bool yours;
  final int index;
  final int count;
  final VoidCallback? onChange;
  final VoidCallback? onDrop;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => _DetailRow(
    badge: Icons.auto_stories_outlined,
    what: 'story',
    index: index,
    count: count,
    title: TextSpan(
      children: [
        if (icon case final icon?)
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: icon,
            ),
          ),
        TextSpan(
          text: '$trait  ',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        TextSpan(text: '$who: $what'),
      ],
    ),
    titleLines: 3,
    says: [
      if (event case final event?) 'At $event',
      if (yours) 'yours',
    ].join(' · '),
    actions: [
      if (onChange != null)
        IconButton(
          tooltip: 'Change it',
          visualDensity: VisualDensity.compact,
          onPressed: onChange,
          icon: const Icon(Icons.edit_outlined),
        ),
      if (onDrop != null)
        IconButton(
          tooltip: 'Drop it',
          visualDensity: VisualDensity.compact,
          onPressed: onDrop,
          icon: const Icon(Icons.block),
        ),
    ],
    onPrevious: onPrevious,
    onNext: onNext,
    onTap: onChange,
  );
}

/// A trait fact summary the proposal rewrites -- the [index]th of
/// [count]: whose ([person]) and which ([fact]), and what changes in it
/// ([change]: what's new in it, cut short -- see [factChange]). Tapping it calls [onOpen],
/// to read it whole beside what it is now; with buttons to go to the one
/// before it ([onPrevious]) and after it ([onNext]).
class ProposalFactStrip extends StatelessWidget {
  const ProposalFactStrip({
    super.key,
    required this.person,
    required this.fact,
    required this.change,
    required this.index,
    required this.count,
    this.isNew = false,
    this.onOpen,
    this.onPrevious,
    this.onNext,
  });

  final String person;
  final String fact;
  final String change;

  /// Whether it's their first summary of it.
  final bool isNew;
  final int index;
  final int count;
  final VoidCallback? onOpen;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => _DetailRow(
    badge: Icons.psychology_outlined,
    what: 'fact',
    index: index,
    count: count,
    title: TextSpan(
      children: [
        TextSpan(
          text: '$person · $fact  ',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        TextSpan(text: change),
      ],
    ),
    titleLines: 3,
    says: isNew ? 'Their first summary of it' : 'Tap to compare with now',
    actions: [
      if (onOpen != null)
        IconButton(
          tooltip: 'Compare with what it is now',
          visualDensity: VisualDensity.compact,
          onPressed: onOpen,
          icon: const Icon(Icons.compare_arrows),
        ),
    ],
    onPrevious: onPrevious,
    onNext: onNext,
    onTap: onOpen,
  );
}

/// What's new in [summary] since [previous]: its lines that weren't
/// there, as "Adds: ..."; or, with none -- reworded, or cut -- all of it.
String factChange(String summary, String? previous) {
  if (summary.trim().isEmpty) return '(empty)';
  if (previous == null) return summary;
  String bare(String line) =>
      line.trim().replaceFirst(RegExp(r'^[-*•]\s*'), '');
  final before = {for (final l in previous.split('\n')) bare(l)};
  final added = [
    for (final l in summary.split('\n'))
      if (bare(l).isNotEmpty && !before.contains(bare(l))) bare(l),
  ];
  return added.isEmpty ? summary : 'Adds: ${added.join('; ')}';
}
