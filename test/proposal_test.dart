// Compaction proposals: the model, the server's tools, and reviewing one
// on the Events page -- the band of what happened, edits to it, notes for
// Claude and confirming it.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker_client/outbox/event_outbox.dart';
import 'package:time_tracker_client/outbox/outbox_store.dart';
import 'package:time_tracker_client/widgets/window_cursor.dart';
import 'package:time_tracker_client/widgets/cursor_modes.dart';
import 'package:time_tracker_client/services/app_settings.dart';
import 'package:time_tracker_client/models/event.dart';
import 'package:time_tracker_client/models/goal.dart';
import 'package:time_tracker_client/models/note.dart';
import 'package:time_tracker_client/models/proposal.dart';
import 'package:time_tracker_client/screens/events_screen.dart';
import 'package:time_tracker_client/services/events_repository.dart';
import 'package:time_tracker_client/services/goals_repository.dart';
import 'package:time_tracker_client/services/mcp_client.dart';
import 'package:time_tracker_client/services/notes_repository.dart';
import 'package:time_tracker_client/services/plan_memory.dart';
import 'package:time_tracker_client/services/proposal_repository.dart';
import 'package:time_tracker_client/services/response_cache.dart';
import 'package:time_tracker_client/widgets/day_timeline.dart';
import 'package:time_tracker_client/widgets/hotkeys.dart';
import 'package:time_tracker_client/widgets/other_events.dart';
import 'package:time_tracker_client/widgets/proposal_problem_status.dart';
import 'package:time_tracker_client/widgets/proposal_review.dart';

import 'hold_drag.dart';

/// What the timeline's marks say, for those that say anything: said for
/// accessibility, not drawn.
Iterable<String> markLabels(WidgetTester tester) => [
  for (final mark
      in tester.widget<DayTimeline>(find.byType(DayTimeline)).marks.values)
    ?mark.label,
];

void main() {
  final now = DateTime(2026, 9, 30, 12);
  DateTime at(int hour, [int minute = 0]) =>
      DateTime(2026, 9, 30, hour, minute);
  String iso(int hour, [int minute = 0]) => localIsoTimestamp(at(hour, minute));

  /// The calendar: tea, work and a walk this morning, a talk this
  /// afternoon.
  List<Event> calendar() => [
    Event(id: 'tea', start: at(9), end: at(10), summary: 'Tea'),
    Event(id: 'work', start: at(10), end: at(11), summary: 'Work'),
    Event(id: 'walk', start: at(11), end: at(11, 30), summary: 'Walk'),
    Event(id: 'talk', start: at(14), end: at(15), summary: 'Talk'),
  ];

  /// What Claude says happened from 8 to noon: tea started late, the
  /// walk didn't happen, and an email did.
  Map<String, Object?> proposalJson({
    String state = 'awaiting_review',
    List<Map<String, Object?>> feedback = const [],
  }) => {
    'id': 'abc123def456',
    'revision': 2,
    'state': state,
    'window_start': iso(8),
    'through': iso(12),
    'events': [
      {
        'id': 'tea',
        'summary': 'Tea',
        'start': iso(9, 15),
        'end': iso(10),
        'status': 'adjusted',
        'planned_start': iso(9),
        'planned_end': iso(10),
        'decided_by': 'claude',
      },
      {
        'id': 'work',
        'summary': 'Work',
        'start': iso(10),
        'end': iso(11),
        'status': 'on_schedule',
      },
      {
        'id': 'walk',
        'summary': 'Walk',
        'start': iso(11),
        'end': iso(11, 30),
        'status': 'cancelled',
        'decided_by': 'claude',
      },
      {
        'id': 'abc123def456c1',
        'summary': 'Email',
        'start': iso(11, 30),
        'end': iso(11, 45),
        'status': 'new',
        'decided_by': 'claude',
      },
      {
        'id': 'talk',
        'summary': 'Talk',
        'start': iso(14),
        'end': iso(15),
        'status': 'planned',
      },
    ],
    'feedback': feedback,
    // What each note is for: an edge, added to an event, left out.
    'notes': [
      {'id': 'n0#0', 'timestamp': iso(7), 'description': 'Up', 'use': 'unused'},
      {
        'id': 'n1#1',
        'timestamp': iso(9, 15),
        'description': 'Tea at last',
        'use': 'edge',
        'event_id': 'tea',
        'edge_of': 'tea',
      },
      {
        'id': 'n3#3',
        'timestamp': iso(11, 10),
        'description': 'Rain',
        'use': 'ignored',
        'decided_by': 'claude',
      },
      {
        'id': 'n2#2',
        'timestamp': iso(10, 30),
        'description': 'Bugs',
        'use': 'annotates',
        'event_id': 'work',
      },
    ],
    // As a server before notes said what they're for has them too.
    'timeline': {
      'text': '09:15 Tea',
      'notes': [
        {'id': 'n0#0', 'time': iso(7), 'text': 'Up', 'compacted': true},
        {
          'id': 'n1#1',
          'time': iso(9, 15),
          'text': 'Tea at last',
          'anchors': ['start of Tea'],
        },
        {'id': 'n3#3', 'time': iso(11, 10), 'text': 'Rain', 'ignored': true},
        {
          'id': 'n2#2',
          'time': iso(10, 30),
          'text': 'Bugs',
          'annotates': 'Work',
        },
      ],
    },
  };

  group('Proposal', () {
    test('reads get_proposal', () {
      final proposal = Proposal.fromJson({
        ...proposalJson(
          feedback: [
            {
              'id': 'abc123def456f1',
              'text': 'Tea was later',
              'event_id': 'tea',
              'by': 'user',
              'status': 'answered',
              'reply': 'Moved it to 9:15.',
              'answered_in': 2,
            },
            {
              'id': 'abc123def456f2',
              'text': "Couldn't apply",
              'by': 'server',
              'status': 'open',
            },
          ],
        ),
        'changed_since': ['tea'],
      });
      expect(proposal.revision, 2);
      expect(proposal.state, ProposalState.awaitingReview);
      expect(proposal.windowStart.isAtSameMomentAs(at(8)), isTrue);
      expect(proposal.through.isAtSameMomentAs(at(12)), isTrue);
      expect(proposal.timeline, '09:15 Tea');
      expect(proposal.changedSince, {'tea'});
      expect(
        [for (final e in proposal.reviewed) e.id],
        ['tea', 'work', 'walk', 'abc123def456c1'],
      );
      final tea = proposal.event('tea')!;
      expect(tea.moved, isTrue);
      expect(tea.decidedBy, DecidedBy.claude);
      expect(proposal.event('walk')!.live, isFalse);
      expect(proposal.event('talk')!.reviewed, isFalse);
      expect(proposal.feedback.first.reply, 'Moved it to 9:15.');
      expect(proposal.feedback.last.byUser, isFalse);
      // A note open: waiting for Claude.
      expect(proposal.openFeedback, hasLength(1));
      expect(proposal.confirmable, isFalse);
    });

    test('its notes, by time, each saying what it is for and who said '
        "so -- with the timeline's words for the edges it sets -- after the "
        'latest one compacted last time, there as context', () {
      final notes = Proposal.fromJson(proposalJson()).notes;
      expect(
        [
          for (final n in notes)
            (n.id, n.use, n.eventId, n.decidedBy, n.compacted),
        ],
        [
          // The latest an earlier compaction used, from the timeline.
          ('n0#0', NoteUse.unused, null, null, true),
          ('n1#1', NoteUse.edge, 'tea', null, false),
          ('n2#2', NoteUse.annotates, 'work', null, false),
          ('n3#3', NoteUse.ignored, null, DecidedBy.claude, false),
        ],
      );
      expect(notes[0].text, 'Up');
      expect(notes[1].anchors, ['start of Tea']);
      expect(notes[1].edgeOf, 'tea');
      // From a server that doesn't say what each is for: the timeline.
      final older = Proposal.fromJson({...proposalJson(), 'notes': null}).notes;
      expect(
        [for (final n in older) (n.id, n.use)],
        [
          ('n0#0', NoteUse.unused),
          ('n1#1', NoteUse.edge),
          ('n2#2', NoteUse.annotates),
          ('n3#3', NoteUse.ignored),
        ],
      );
      // Without a timeline either, just its notes.
      final plain = Proposal.fromJson({
        ...proposalJson(),
        'timeline': null,
        'notes': [
          {'id': 'n1#1', 'timestamp': iso(9, 15), 'description': 'Tea'},
        ],
      }).notes;
      expect([for (final n in plain) (n.id, n.text)], [('n1#1', 'Tea')]);
    });

    test("an event without times of its own is where the calendar has it; "
        'without either, left out', () {
      final proposal = Proposal.fromJson({
        ...proposalJson(),
        'events': [
          {
            'id': 'walk',
            'start': null,
            'end': null,
            'planned_start': iso(11),
            'planned_end': iso(11, 30),
            'status': 'merged',
          },
          {'id': 'gone', 'status': 'cancelled'},
        ],
      });
      expect([for (final e in proposal.events!) e.id], ['walk']);
      expect(proposal.event('walk')!.start.isAtSameMomentAs(at(11)), isTrue);
    });

    test('an event shown is cancelled if the proposal cancels it, over '
        "the calendar's own", () {
      final proposal = Proposal.fromJson(proposalJson());
      final walk = proposal
          .event('walk')!
          .toEvent(
            Event.fromJson({
              'id': 'walk',
              'start': iso(11),
              'end': iso(11, 30),
              'effective_priority': 1,
            }),
          );
      expect(walk.isCancelled, isTrue);
      expect(walk.effectivePriority, 1);
      expect(walk.properties.containsKey('status'), isFalse);
    });
  });

  group('the layer', () {
    test("reads where its layer ends, what it cut and covered, and the "
        "calendar edits made around it; a server before the layer's, "
        'without them', () {
      final old = Proposal.fromJson(proposalJson());
      expect(old.layerEnd.isAtSameMomentAs(at(12)), isTrue);
      expect(old.calendarEdits, isEmpty);
      expect(old.event('talk')!.implied, isFalse);

      final proposal = Proposal.fromJson({
        ...proposalJson(),
        'layer_end': iso(14, 30),
        'events': [
          {
            'id': 'talk',
            'summary': 'Talk',
            'start': iso(14, 30),
            'end': iso(15),
            'status': 'adjusted',
            'planned_start': iso(14),
            'planned_end': iso(15),
            'cut_by': 'abc123def456u1',
            'cut_by_summary': 'Dance class',
          },
        ],
        'calendar_edits': [
          {
            'event_id': 'call',
            'summary': 'Call',
            'start': iso(11),
            'end': iso(11, 30),
            'kind': 'freed',
            'overlaps': {
              'event_id': 'work',
              'summary': 'Work',
              'start': iso(10),
              'end': iso(12),
            },
          },
        ],
      });
      expect(proposal.layerEnd.isAtSameMomentAs(at(14, 30)), isTrue);
      final talk = proposal.event('talk')!;
      expect(talk.cut, isTrue);
      expect(talk.impliedByName, 'Dance class');
      // Not the event's own.
      expect(talk.toEvent().properties.containsKey('cut_by'), isFalse);
      final edit = proposal.calendarEdits.single;
      expect(edit.kind, CalendarEditKind.freed);
      expect(edit.event.summary, 'Call');
      expect(edit.overlaps!.end.isAtSameMomentAs(at(12)), isTrue);
    });

    ProposalEvent event(
      String id,
      int from,
      int to, {
      String status = 'on_schedule',
      String? by,
    }) => ProposalEvent.fromJson({
      'id': id,
      'summary': id,
      'start': iso(from),
      'end': iso(to),
      'status': status,
      'decided_by': ?by,
    })!;

    test('what the layer runs over is cut, covered or split -- worked out '
        'afresh each time -- and a covered one counts unless answered', () {
      final layer = implyLayer(
        [
          event('sleep', 0, 9),
          event('dance', 8, 11, status: 'new', by: 'user'),
          event('journal', 9, 10),
          event('work', 10, 13),
          event('gym', 7, 15, status: 'planned'),
        ],
        at(12),
        answers: {'journal': false},
      );
      ProposalEvent of(String id) => layer.firstWhere((e) => e.id == id);
      expect(of('sleep').cutBy, 'dance');
      expect(of('sleep').end.isAtSameMomentAs(at(8)), isTrue);
      expect(of('sleep').plannedEnd!.isAtSameMomentAs(at(9)), isTrue);
      expect(of('journal').covered, isTrue);
      expect(of('journal').countsAgainstFollowThrough, isFalse);
      expect(of('work').start.isAtSameMomentAs(at(11)), isTrue);
      // Split around it: the later piece new.
      expect(of('gym').end.isAtSameMomentAs(at(8)), isTrue);
      expect(of('gym~1').status, ProposalEventStatus.created);
      expect(of('gym~1').start.isAtSameMomentAs(at(11)), isTrue);
      expect(layerEndOf(layer, at(10)).isAtSameMomentAs(at(11)), isTrue);

      // The dance class gone: each as planned again.
      final again = implyLayer([
        for (final e in layer)
          if (e.id != 'dance') e,
      ], at(12));
      expect(again.any((e) => e.implied || e.splitPiece), isFalse);
      expect(
        again.firstWhere((e) => e.id == 'sleep').end.isAtSameMomentAs(at(9)),
        isTrue,
      );
    });

    test("an update of an event the layer cut keeps the edges it doesn't "
        'set where the layer had them, as the server does', () {
      final layer = implyLayer([
        event('commute', 22, 24, status: 'adjusted', by: 'claude'),
        event('sleep', 23, 31),
        event('work', 9, 12),
      ], at(30));
      ProposalEvent of(String id) => layer.firstWhere((e) => e.id == id);
      expect(of('sleep').cut, isTrue);

      // Its end dragged later: the start stays where the layer cut it.
      final later = withCutEdges(of('sleep'), {'end': iso(33)});
      expect(later, {'start': iso(24), 'end': iso(33)});
      // Renamed: both edges kept.
      expect(withCutEdges(of('sleep'), {'summary': 'Nap'}), {
        'start': iso(24),
        'end': iso(31),
        'summary': 'Nap',
      });
      // What it sets wins.
      expect(withCutEdges(of('sleep'), {'start': iso(25)})['start'], iso(25));
      // One the layer didn't cut is left to the plan.
      expect(withCutEdges(of('work'), {'end': iso(13)}), {'end': iso(13)});
      expect(withCutEdges(null, {'end': iso(13)}), {'end': iso(13)});
    });

    test('follow-through answers go in amend_proposal on their own, and '
        'are kept as they wait', () {
      const edits = ProposalEdits(
        followThrough: [(eventId: 'gym', countsAgainstFollowThrough: false)],
      );
      expect(edits.toJson(), {
        'follow_through': [
          {'event_id': 'gym', 'counts_against_follow_through': false},
        ],
      });
      expect(ProposalEdits.fromJson(edits.toJson()).followThrough, [
        (eventId: 'gym', countsAgainstFollowThrough: false),
      ]);
      expect(edits.eventIds, {'gym'});
      expect(
        const ProposalEdits().toJson().containsKey('follow_through'),
        isFalse,
      );
    });
  });

  group('goal changes', () {
    test('reads the changes it makes to goals, those the user settled, and '
        'the recap points that cite them', () {
      final proposal = Proposal.fromJson({
        ...proposalJson(),
        'goal_changes': [
          {
            'goal_id': 'recipe',
            'title': 'Recipe sent to Kopal',
            'path': ['Kitchen'],
            'status': 'done',
            'at': iso(10, 30),
            'note_ids': ['n2#2'],
            'retry_deadline': null,
            'decided_by': 'claude',
          },
          {
            'goal_id': 'fence',
            'title': 'Fence fixed',
            'path': <String>[],
            'status': 'missed',
            'at': iso(12),
            'retry_deadline': '2026-10-05',
            'decided_by': 'user',
          },
          // A server that gives neither title nor path.
          {'goal_id': 'gone', 'status': 'obsolete', 'at': null},
          {'status': 'done'},
        ],
        'settled_goal_changes': [
          {
            'goal_id': 'fence',
            'use': 'change',
            'status': 'missed',
            'at': iso(12),
            'retry_deadline': '2026-10-05',
          },
          {
            'goal_id': 'bread',
            'use': 'apply',
            'status': 'done',
            'at': iso(11),
            'retry_deadline': null,
          },
          {
            'goal_id': 'nap',
            'use': 'drop',
            'status': null,
            'at': null,
            'retry_deadline': null,
          },
          {'goal_id': 'odd', 'use': 'unknown'},
        ],
        'recap': {
          'overview': 'Kopal has the recipe',
          'did': [
            {
              'text': 'Marked the recipe done',
              'goal_ids': ['recipe'],
              'note_ids': ['n2#2'],
            },
          ],
        },
      });
      expect(
        [
          for (final c in proposal.goalChanges)
            (
              c.goalId,
              c.name,
              c.path.join(','),
              c.status,
              c.at?.toLocal(),
              c.noteIds.join(','),
              c.retryDeadline,
              c.decidedBy,
              c.retries,
            ),
        ],
        [
          (
            'recipe',
            'Recipe sent to Kopal',
            'Kitchen',
            'done',
            at(10, 30),
            'n2#2',
            null,
            DecidedBy.claude,
            false,
          ),
          (
            'fence',
            'Fence fixed',
            '',
            'missed',
            at(12),
            '',
            '2026-10-05',
            DecidedBy.user,
            true,
          ),
          ('gone', 'gone', '', 'obsolete', null, '', null, null, false),
        ],
      );
      expect(proposal.goalChange('fence')?.title, 'Fence fixed');
      expect(proposal.goalChange('nap'), isNull);
      expect(
        [
          for (final s in proposal.settledGoalChanges)
            (s.goalId, s.use, s.status, s.at?.toLocal(), s.retryDeadline),
        ],
        [
          ('fence', GoalChangeUse.change, 'missed', at(12), '2026-10-05'),
          ('bread', GoalChangeUse.apply, 'done', at(11), null),
          ('nap', GoalChangeUse.drop, null, null, null),
        ],
      );
      expect(proposal.recap!.did.single.goalIds, ['recipe']);
      // Kept by the app's own revisions.
      expect(proposal.copyWith(revision: 3).goalChanges, hasLength(3));
      // From a server without them.
      final older = Proposal.fromJson(proposalJson());
      expect(older.goalChanges, isEmpty);
      expect(older.settledGoalChanges, isEmpty);
    });

    test('settling them, in amend_proposal: applied, dropped, changed, or '
        'missed and tried again -- sent only when there are some', () {
      const edits = ProposalEdits(
        goalChanges: [
          (
            goalId: 'recipe',
            use: GoalChangeUse.apply,
            status: null,
            at: null,
            retryDeadline: null,
            retryFit: null,
          ),
          (
            goalId: 'nap',
            use: GoalChangeUse.drop,
            status: null,
            at: null,
            retryDeadline: null,
            retryFit: null,
          ),
          (
            goalId: 'fence',
            use: GoalChangeUse.change,
            status: 'obsolete',
            at: null,
            retryDeadline: null,
            retryFit: null,
          ),
          (
            goalId: 'bread',
            use: GoalChangeUse.change,
            status: 'missed',
            at: null,
            retryDeadline: '2026-10-05',
            retryFit: null,
          ),
        ],
      );
      expect(edits.isEmpty, isFalse);
      final json = edits.toJson();
      expect(json, {
        'goal_changes': [
          {'goal_id': 'recipe', 'use': 'apply'},
          {'goal_id': 'nap', 'use': 'drop'},
          {'goal_id': 'fence', 'use': 'change', 'status': 'obsolete'},
          {
            'goal_id': 'bread',
            'use': 'change',
            'status': 'missed',
            'retry_deadline': '2026-10-05',
          },
        ],
      });
      // Kept waiting to be sent, and read back.
      expect(ProposalEdits.fromJson(json).goalChanges, edits.goalChanges);
      // A time, when given, as the server takes it.
      final timed = ProposalEdits(
        goalChanges: [
          (
            goalId: 'recipe',
            use: GoalChangeUse.change,
            status: 'done',
            at: at(10, 30),
            retryDeadline: null,
            retryFit: null,
          ),
        ],
      );
      expect(timed.toJson()['goal_changes'], [
        {
          'goal_id': 'recipe',
          'use': 'change',
          'status': 'done',
          'at': iso(10, 30),
        },
      ]);
      expect(
        ProposalEdits.fromJson(timed.toJson()).goalChanges.single.at?.toLocal(),
        at(10, 30),
      );
      // None: not sent, so an older server takes the rest.
      expect(
        const ProposalEdits(asPlanned: ['tea'])
            .toJson()
            .containsKey('goal_changes'),
        isFalse,
      );
    });

    test("confirming says what applying it left for the user: a goal change "
        'the goals refused', () {
      final outcome = ProposalOutcome.fromJson({
        'status': 'applied',
        'message': 'Applied.',
        'warnings': [
          "the goal change to fence (missed) wasn't made: it has open "
              'sub-goals. Make it with update_goals if it still applies.',
        ],
      });
      expect(outcome.status, ProposalOutcomeStatus.applied);
      expect(outcome.warnings, hasLength(1));
      expect(ProposalOutcome.fromJson({'status': 'applied'}).warnings, isEmpty);
      // As the server has it: in the applied revision's warnings, with
      // those it had before.
      final before = Proposal.fromJson({
        ...proposalJson(),
        'warnings': ['A note was left out.'],
      });
      final applied = ProposalOutcome.fromJson({
        'status': 'applied',
        'proposal': {
          ...proposalJson(state: 'applied'),
          'warnings': [
            'A note was left out.',
            "the goal change to fence (missed) wasn't made: it has open "
                'sub-goals.',
          ],
        },
      });
      expect(applied.warnings, hasLength(2));
      expect(applied.warningsSince(before), [
        "the goal change to fence (missed) wasn't made: it has open "
            'sub-goals.',
      ]);
    });
  });

  group('ProposalEvent', () {
    test('reads whether a historical note revisits it, and marks it so', () {
      final breakfast = ProposalEvent.fromJson({
        'id': 'breakfast',
        'summary': 'Breakfast',
        'start': localIsoTimestamp(DateTime(2026, 9, 28, 7)),
        'end': localIsoTimestamp(DateTime(2026, 9, 28, 7, 30)),
        'status': 'on_schedule',
        'decided_by': 'claude',
        'revisited': true,
      })!;
      final tea = ProposalEvent.fromJson({
        'id': 'tea',
        'start': iso(9),
        'end': iso(10),
        'status': 'on_schedule',
      })!;

      expect(breakfast.revisited, isTrue);
      expect(tea.revisited, isFalse);
      // The proposal's, not the event's.
      expect(breakfast.toEvent().properties, isNot(contains('revisited')));
      final mark = proposalMark(breakfast, changed: true, time: (t) => '$t');
      expect(mark.label, 'Revisited · Claude');
      expect(mark.icon, Icons.update);
      final proposal = Proposal.fromJson({
        ...proposalJson(),
        'events': [breakfast.properties, ...proposalJson()['events'] as List],
      });
      expect([for (final e in proposal.revisited) e.id], ['breakfast']);
      expect(Proposal.fromJson(proposalJson()).revisited, isEmpty);
    });

    test("reads an event's goals, and shows them on it", () {
      final email = ProposalEvent.fromJson({
        'id': 'abc123def456c1',
        'summary': 'Email',
        'start': iso(11, 30),
        'end': iso(11, 45),
        'status': 'new',
        'goals': [
          {'goal_id': 'ship', 'minutes': 10, 'percent': null},
          {'goal_id': 'read'},
        ],
      })!;

      expect(email.goals, const [
        GoalShare('ship', minutes: 10),
        GoalShare('read'),
      ]);
      expect(email.toEvent().goals, email.goals);
      // None, without them.
      expect(
        ProposalEvent.fromJson({
          'id': 'tea',
          'start': iso(9),
          'end': iso(10),
          'status': 'on_schedule',
        })!.goals,
        isEmpty,
      );
    });
  });

  group('edits', () {
    final tea = Event.fromJson({
      'id': 'tea',
      'start': iso(9),
      'end': iso(10),
      'description': 'Green',
    });

    test('an update is the event, as update_event takes it: only what '
        'changed, set, and what was cleared', () {
      expect(
        proposalUpdate(tea, {
          'summary': 'Chai',
          'start': iso(9, 15),
          'action_ids': ['drink'],
          'location': 'The café',
          'priority': 1,
          'facts': null,
        }),
        {
          'event': {
            'id': 'tea',
            'summary': 'Chai',
            'start': iso(9, 15),
            'action_ids': ['drink'],
            'location': 'The café',
            'priority': 1,
          },
          'clear_fields': ['facts'],
        },
      );
    });

    test('goals are set, and cleared, on an update or a create', () {
      final shares = [
        {'goal_id': 'ship', 'minutes': 20},
      ];
      expect(proposalUpdate(tea, {'goals': shares}), {
        'event': {'id': 'tea', 'goals': shares},
      });
      expect(proposalUpdate(tea, {'goals': <Object?>[]}), {
        'event': {'id': 'tea', 'goals': <Object?>[]},
      });
      expect(proposalUpdate(tea, {'goals': null}), {
        'event': {'id': 'tea'},
        'clear_fields': ['goals'],
      });
      expect(
        proposalCreate({
          'summary': 'Tea',
          'start': iso(9),
          'end': iso(10),
          'goals': shares,
        }),
        {'summary': 'Tea', 'start': iso(9), 'end': iso(10), 'goals': shares},
      );
    });

    test('a description is the whole of it, changed as the user likes', () {
      expect(proposalUpdate(tea, {'description': 'Black, no sugar'}), {
        'event': {'id': 'tea', 'description': 'Black, no sugar'},
      });
      expect(proposalUpdate(tea, {'description': null}), {
        'event': {'id': 'tea'},
        'clear_fields': ['description'],
      });
    });

    test("what a proposal won't take is refused", () {
      expect(
        () => proposalUpdate(tea, {'priority': null}),
        throwsA(
          isA<ProposalEditException>().having(
            (e) => e.message,
            'message',
            contains("can't clear an event's priority"),
          ),
        ),
      );
      expect(
        () => proposalUpdate(tea, {'judgments': null}),
        throwsA(isA<ProposalEditException>()),
      );
      expect(
        () => proposalCreate({
          'summary': 'Tea',
          'judgments': <String, Object?>{},
        }),
        throwsA(isA<ProposalEditException>()),
      );
      expect(
        proposalCreate({
          'summary': 'Tea',
          'start': iso(9),
          'end': iso(10),
          'location': 'The café',
          'priority': 2,
          'description': 'Green',
          'facts': null,
        }),
        {
          'summary': 'Tea',
          'start': iso(9),
          'end': iso(10),
          'location': 'The café',
          'priority': 2,
          'description': 'Green',
        },
      );
    });

    test("the events in a new one's way: trimmed, cancelled as changes of "
        'plan, and the rest of one split, as creates', () {
      final work = Event.fromJson({
        'id': 'work',
        'start': iso(10),
        'end': iso(11),
        'summary': 'Work',
        'location': 'Office',
        'action_ids': ['w'],
      });
      final edits = ProposalEdits.over(
        Overwrite(
          updates: [
            (tea, {'end': iso(9, 30)}),
          ],
          cancels: [work],
          creates: [
            {
              'summary': 'Work',
              'location': 'Office',
              'start': iso(10, 30),
              'end': iso(11),
            },
          ],
        ),
        creates: [
          {'summary': 'Email', 'start': iso(9, 30), 'end': iso(10)},
        ],
      );
      expect(edits.toJson(), {
        'updates': [
          {
            'event': {'id': 'tea', 'end': iso(9, 30)},
          },
        ],
        'creates': [
          {'summary': 'Email', 'start': iso(9, 30), 'end': iso(10)},
          // What's left of the one split: where it was, what it was.
          {
            'summary': 'Work',
            'location': 'Office',
            'start': iso(10, 30),
            'end': iso(11),
          },
        ],
        'cancels': [
          {'event_id': 'work', 'counts_against_follow_through': false},
        ],
      });
      expect(edits.eventIds, {'tea', 'work'});
    });
  });

  group('McpProposalRepository', () {
    test('asks for the open proposal, with what changed since a revision; '
        'none when none is open', () async {
      var open = true;
      final client = _Client(
        (name, _) => switch (name) {
          'get_compaction_status' => {
            'last_compaction': iso(8),
            'proposal': open
                ? {'id': 'abc123def456', 'revision': 2, 'open_feedback': 0}
                : null,
          },
          'get_proposal' => {
            ...proposalJson(),
            'changed_since': ['tea'],
          },
          _ => null,
        },
      );
      final repository = McpProposalRepository(client);
      final proposal = await repository.current(sinceRevision: 1);
      expect(_calls(client), [
        ['get_compaction_status', <String, Object?>{}],
        [
          'get_proposal',
          {'proposal_id': 'abc123def456', 'since_revision': 1},
        ],
      ]);
      expect(proposal!.changedSince, {'tea'});

      open = false;
      expect(await repository.current(), isNull);
    });

    test('once it no longer plans, keeps the events it last planned, from '
        'run to run', () async {
      Map<String, Object?> answer = proposalJson();
      final client = _Client(
        (name, _) => switch (name) {
          'get_compaction_status' => {
            'proposal': {
              'id': 'abc123def456',
              'revision': 2,
              'open_feedback': 0,
            },
          },
          'get_proposal' => answer,
          _ => null,
        },
      );
      final cache = InMemoryResponseCache();
      final repository = McpProposalRepository(client, cache: cache);
      expect((await repository.current())!.plans, isTrue);

      answer = {...proposalJson(), 'events': null, 'problem': 'Work went.'};
      final broken = (await repository.current())!;
      expect(broken.plans, isFalse);
      expect(broken.lastPlanned, isTrue);
      expect(broken.problem, 'Work went.');
      expect(broken.event('abc123def456c1')?.summary, 'Email');
      // Kept so, and still, while it doesn't plan.
      final kept = await McpProposalRepository(
        client,
        cache: cache,
      ).cachedCurrent();
      expect(kept!.lastPlanned, isTrue);
      expect(kept.events, hasLength(5));
      expect((await repository.current())!.events, hasLength(5));

      // Not another proposal's.
      answer = {...proposalJson(), 'id': 'fedcba987654', 'events': null};
      expect((await repository.current())!.events, isNull);
    });

    test('amends, from the revision shown; a refusal throws', () async {
      final client = _Client(
        (name, args) => args['revision'] == 1
            ? {
                ...proposalJson(),
                'refused': ['tea: overlaps Work'],
              }
            : {
                ...proposalJson(),
                'revision': 3,
                'replaced': ['tea'],
              },
      );
      final repository = McpProposalRepository(client);
      final proposal = Proposal.fromJson(proposalJson());
      final amended = await repository.amend(
        proposal,
        const ProposalEdits(
          cancels: [(eventId: 'work', countsAgainstFollowThrough: true)],
          asPlanned: ['tea', 'n1#1'],
          notes: [
            (noteId: 'n2#2', ignore: true, eventId: null),
            (noteId: 'n3#3', ignore: false, eventId: 'tea'),
          ],
        ),
      );
      expect(_calls(client), [
        [
          'amend_proposal',
          {
            'proposal_id': 'abc123def456',
            'revision': 2,
            'cancels': [
              {'event_id': 'work', 'counts_against_follow_through': true},
            ],
            'as_planned': ['tea', 'n1#1'],
            'notes': [
              {'note_id': 'n2#2', 'use': 'ignore'},
              {'note_id': 'n3#3', 'use': 'annotate', 'event_id': 'tea'},
            ],
          },
        ],
      ]);
      expect(amended.revision, 3);
      expect(amended.replaced, ['tea']);

      await expectLater(
        repository.amend(
          Proposal.fromJson({...proposalJson(), 'revision': 1}),
          const ProposalEdits(asPlanned: ['tea']),
        ),
        throwsA(
          isA<McpException>().having(
            (e) => e.message,
            'message',
            contains('tea: overlaps Work'),
          ),
        ),
      );
    });

    test(
      'leaves and withdraws notes; confirms, finishes and abandons',
      () async {
        final client = _Client(
          (name, _) => switch (name) {
            'add_proposal_note' => {
              'id': 'abc123def456f1',
              'text': 'Tea was later',
              'event_id': 'tea',
              'status': 'open',
            },
            'confirm_proposal' => {
              'status': 'rechecked',
              'message': 'The calendar changed.',
              'proposal': {...proposalJson(), 'revision': 3},
            },
            'finish_proposal' => {'status': 'rebuilt'},
            _ => null,
          },
        );
        final repository = McpProposalRepository(client);
        final proposal = Proposal.fromJson(proposalJson());
        final note = await repository.addNote(
          proposal,
          'Tea was later',
          eventId: 'tea',
        );
        expect(note.open, isTrue);
        await repository.addNote(proposal, 'Not rain: snow', noteId: 'n3#3');
        await repository.withdrawNote(note.id);
        final confirmed = await repository.confirm(proposal);
        expect(confirmed.status, ProposalOutcomeStatus.rechecked);
        expect(confirmed.proposal!.revision, 3);
        expect(
          (await repository.finish(proposal)).status,
          ProposalOutcomeStatus.rebuilt,
        );
        await repository.abandon(proposal);
        expect(_calls(client), [
          [
            'add_proposal_note',
            {
              'proposal_id': 'abc123def456',
              'text': 'Tea was later',
              'event_id': 'tea',
            },
          ],
          [
            'add_proposal_note',
            {
              'proposal_id': 'abc123def456',
              'text': 'Not rain: snow',
              'note_id': 'n3#3',
            },
          ],
          [
            'withdraw_proposal_note',
            {'feedback_id': 'abc123def456f1'},
          ],
          [
            'confirm_proposal',
            {'proposal_id': 'abc123def456', 'revision': 2},
          ],
          [
            'finish_proposal',
            {'proposal_id': 'abc123def456'},
          ],
          [
            'abandon_compaction',
            {'proposal_id': 'abc123def456'},
          ],
        ]);
      },
    );
  });

  group('extending it', () {
    test("says where Claude's revision ran to, and what the user added", () {
      final p = Proposal.fromJson({
        ...proposalJson(),
        'through': iso(12),
        'claude_through': iso(11),
      });
      expect(p.claudeThrough!.isAtSameMomentAs(at(11)), isTrue);
      expect(p.extended, isTrue);
      expect(p.inExtension(at(11, 30)), isTrue);
      expect(p.inExtension(at(11)), isFalse);
      // From a server that doesn't say: not extended.
      expect(Proposal.fromJson(proposalJson()).extended, isFalse);
    });

    test('says when it was asked to run only so far, and keeps to the '
        'time it is extended to', () {
      final p = Proposal.fromJson({
        ...proposalJson(),
        'through': iso(11),
        'requested_through': iso(11),
      });
      expect(p.kept, isTrue);
      expect(p.requestedThrough!.isAtSameMomentAs(at(11)), isTrue);
      final extended = p.copyWith(through: at(12));
      expect(extended.requestedThrough!.isAtSameMomentAs(at(12)), isTrue);
      // One that runs to now asks for no time, extended or not.
      final toNow = Proposal.fromJson(proposalJson());
      expect(toNow.kept, isFalse);
      expect(toNow.copyWith(through: at(12)).kept, isFalse);
    });

    test(
      "an edit's through is sent, kept while it waits, and shown at once",
      () {
        final edits = ProposalEdits(through: at(12, 30));
        expect(edits.isEmpty, isFalse);
        expect(edits.toJson(), {'through': iso(12, 30)});
        expect(
          ProposalEdits.fromJson(edits.toJson()).through!
              .isAtSameMomentAs(at(12, 30)),
          isTrue,
        );
        final waiting = PendingEventWrite(
          id: 'w1',
          kind: EventWriteKind.amend,
          label: 'Extend',
          made: now,
          proposalId: 'abc123def456',
          edits: edits,
        );
        final shown = waiting.projectProposal(
          Proposal.fromJson(proposalJson()),
        );
        expect(shown.through.isAtSameMomentAs(at(12, 30)), isTrue);
        expect(shown.claudeThrough!.isAtSameMomentAs(at(12)), isTrue);
      },
    );
  });

  group('reviewing on the Events page', () {
    Finder inDialog(Finder f) =>
        find.descendant(of: find.byType(AlertDialog), matching: f);

    late _HeldEvents events;
    late _Proposals proposals;
    EventOutbox? outbox;

    /// Opens the page on the proposal -- [queued], its changes going by way
    /// of an [outbox], sent when it's flushed.
    Future<void> open(
      WidgetTester tester, {
      Map<String, Object?>? json,
      Map<String, int>? seen,
      Map<int, Set<String>> changed = const {},
      NotesRepository? notes,
      bool queued = false,
      bool hidden = false,
      ProposalProblemStatus? problem,
      List<Goal>? goals,
      List<Event> also = const [],
      Stream<Event>? showEvents,
      Hotkeys? hotkeys,
    }) async {
      // A phone's height: the bar and its details, and the morning, in
      // view.
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      events = _HeldEvents([...calendar(), ...also]);
      proposals = _Proposals(
        Proposal.fromJson(json ?? proposalJson()),
        events: events,
        changed: changed,
      )..hidden = hidden;
      outbox = queued
          ? EventOutbox(
              store: InMemoryOutboxStore(),
              events: events,
              proposals: proposals,
              notices: ProposalNotices(persist: false),
            )
          : null;
      if (outbox case final o?) addTearDown(o.dispose);
      Widget withGoals(Widget child) => goals == null
          ? child
          : PlanMemoryScope(
              memory: PlanMemory()..goals = goals,
              child: GoalsScope(
                repository: InMemoryGoalsRepository(goals),
                child: child,
              ),
            );
      await tester.pumpWidget(
        withGoals(
          MaterialApp(
            navigatorObservers: [?hotkeys],
            builder: hotkeys == null
                ? null
                : (context, child) =>
                      HotkeyScope(hotkeys: hotkeys, child: child!),
            // An hour's grid and no other stops: each step an hour.
            home: AppSettingsScope(
              settings:
                  AppSettings(persist: false, grid: const Duration(hours: 1))
                    ..setSnap(const {})
                    ..setEndMode(EndMode.keep),
              child: EventsScreen(
                repository: events,
                serverLabel: 'offline demo',
                proposals: proposals,
                proposalSeen: ProposalSeenStore(persist: false, seen: seen),
                notesRepository: notes,
                eventOutbox: outbox,
                proposalProblem: problem,
                showEventRequests: showEvents,
                clock: () => now,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Drags the box, by itself, [by].
    Future<void> dragBox(WidgetTester tester, Duration by) async {
      final box = find.byTooltip(RegExp(r'^Hold and drag to move the event'));
      await tester.ensureVisible(box);
      await tester.pumpAndSettle();
      await holdAndDrag(
        tester,
        box,
        Offset(0, by.inMinutes * defaultTimelineScale),
      );
      await tester.pumpAndSettle();
    }

    // Confirm: the bar's main button, or -- with more to review -- the
    // smaller one beside Next.
    final confirmButton = find.ancestor(
      of: find.text('Confirm'),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );

    /// Confirms it: its Confirm, then -- asked first -- the dialog's.
    Future<void> confirmIt(WidgetTester tester) async {
      await tester.ensureVisible(confirmButton);
      await tester.pumpAndSettle();
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Confirm'),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// [proposalJson] with two stories of traits done well: one Claude's at
    /// the tea, by someone in People; one by someone else, at no event.
    Map<String, Object?> withStories() => {
      ...proposalJson(),
      'trait_examples': [
        {
          'id': 's1',
          'trait_id': 'patient',
          'trait_name': 'Patient',
          'when': '2026-09-30',
          'person_id': 'p1',
          'person_name': 'Robin',
          'what': 'Waited for the kettle without a word',
          'why': 'Let it take the time it took',
          'event_id': 'tea',
          'decided_by': 'claude',
        },
        {
          'id': 's2',
          'trait_id': 'patient',
          'trait_name': 'Patient',
          'when': '2026-09-30',
          'who': 'A cashier',
          'what': 'Counted out the change twice, smiling',
          'why': 'Took care rather than hurrying',
          'decided_by': 'claude',
        },
      ],
    };

    for (final queued in [false, true]) {
      testWidgets('its stories are listed from its menu, and one dropped '
          'leaves it${queued ? ', shown so while it waits to save' : ''}', (
        tester,
      ) async {
        await open(tester, json: withStories(), queued: queued);
        expect(find.textContaining('· 2 stories'), findsOneWidget);
        await tester.tap(find.byTooltip('More'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Stories it adds (2)'));
        await tester.pumpAndSettle();
        expect(
          find.text('Waited for the kettle without a word'),
          findsOneWidget,
        );
        expect(find.textContaining('Robin'), findsOneWidget);
        expect(find.textContaining('A cashier'), findsOneWidget);
        expect(find.text('At Tea'), findsOneWidget);
        expect(find.text('Why: Let it take the time it took'), findsOneWidget);

        await tester.tap(find.byTooltip('More for this story').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Drop'));
        await tester.pumpAndSettle();
        expect(find.text('Waited for the kettle without a word'), findsNothing);
        expect(find.textContaining('1 dropped'), findsOneWidget);
        await outbox?.flush();
        await tester.pumpAndSettle();
        expect(proposals.amends.last.toJson()['trait_examples'], [
          {'id': 's1', 'use': 'drop'},
        ]);
        expect(
          [for (final s in proposals.proposal!.traitExamples) s.id],
          ['s2'],
        );
      });
    }

    testWidgets('a story is changed: the fields changed, laid over it', (
      tester,
    ) async {
      await open(tester, json: withStories());
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stories it adds (2)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More for this story').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'What they did'),
        'Counted out the change twice',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(proposals.amends.last.toJson()['trait_examples'], [
        {'id': 's2', 'use': 'change', 'what': 'Counted out the change twice'},
      ]);
      expect(find.text('Counted out the change twice'), findsOneWidget);
      expect(find.textContaining('yours'), findsOneWidget);
    });

    testWidgets('its details open on its notes, the tabs in review order, '
        'stories and facts among them', (tester) async {
      await open(
        tester,
        json: {
          ...withStories(),
          'recap': {
            'overview': 'A quiet morning',
            'unsure': [
              {
                'text': 'Whether the walk was moved',
                'event_ids': ['walk'],
              },
            ],
          },
          'fact_summaries': [
            {
              'person_id': 'p1',
              'fact': 'kind/what_matters',
              'summary': '- Learning the cello',
              'previous': '- Learning the piano',
            },
          ],
        },
      );
      final titles = [
        for (final t in [
          'Notes (',
          'Stories (',
          'Claude (',
          'Facts (',
          'Follow-through (',
        ])
          tester.getTopLeft(find.textContaining(t).first).dx,
      ];
      expect([...titles]..sort(), titles);
      // On the notes.
      expect(find.textContaining('Tea at last'), findsOneWidget);

      await tester.tap(find.textContaining('Stories ('));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Robin: Waited for the kettle without a word'),
        findsOneWidget,
      );
      expect(find.textContaining('At Tea'), findsOneWidget);
      await tester.tap(find.byTooltip('Next story'));
      await tester.pumpAndSettle();
      expect(find.textContaining('A cashier: Counted out'), findsOneWidget);
      await tester.tap(find.byTooltip('Drop it'));
      await tester.pumpAndSettle();
      expect(proposals.amends.last.toJson()['trait_examples'], [
        {'id': 's2', 'use': 'drop'},
      ]);

      await tester.tap(find.textContaining('Facts ('));
      await tester.pumpAndSettle();
      expect(find.textContaining('Adds: Learning the cello'), findsOneWidget);
      await tester.tap(find.byTooltip('Compare with what it is now'));
      await tester.pumpAndSettle();
      expect(find.text('- Learning the piano'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // The chip by its window goes to what Claude's unsure of.
      await tester.tap(find.byTooltip('Claude is unsure of 1 thing'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Whether the walk was moved'), findsOneWidget);
    });

    testWidgets("one without stories doesn't offer them", (tester) async {
      await open(tester);
      expect(find.textContaining('stor'), findsNothing);
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Stories it adds'), findsNothing);
    });

    testWidgets(
      'its bar names the earlier events historical notes revisit, and '
      'goes to them',
      (tester) async {
        await open(
          tester,
          json: {
            ...proposalJson(),
            'events': [
              {
                'id': 'breakfast',
                'summary': 'Breakfast',
                'start': localIsoTimestamp(DateTime(2026, 9, 28, 7)),
                'end': localIsoTimestamp(DateTime(2026, 9, 28, 7, 30)),
                'status': 'on_schedule',
                'decided_by': 'claude',
                'revisited': true,
              },
              ...proposalJson()['events'] as List,
            ],
          },
        );

        final line = find.textContaining(
          'Historical notes revisit Breakfast, ',
        );
        expect(line, findsOneWidget);
        expect(
          tester.widget<Text>(line).data,
          endsWith('what happened changes, not when.'),
        );
        expect(find.text('Breakfast'), findsNothing);

        await tester.tap(line);
        await tester.pumpAndSettle();

        expect(find.text('Breakfast'), findsOneWidget);
        expect(markLabels(tester), contains('Revisited · Claude'));
      },
    );

    testWidgets('one that no longer plans says why at the foot of the page, '
        'not in its bar over the calendar', (tester) async {
      final problem = ProposalProblemStatus();
      addTearDown(problem.dispose);
      const why =
          'Sleep at 11:00 PM overlaps Dinner, which the calendar moved since '
          'it was planned, and much more besides.';
      await open(
        tester,
        json: {...proposalJson(), 'events': null, 'problem': why},
        problem: problem,
      );

      expect(find.byType(ProposalBar), findsOneWidget);
      expect(find.textContaining('Sleep at 11:00 PM overlaps'), findsNothing);
      expect(problem.problem, why);
      final line = problem.line(tester.element(find.byType(EventsScreen)));
      expect(line?.needsYou, isTrue);

      // Gone with the page.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(problem.problem, isNull);
    });

    testWidgets('queued, confirming waits to save, then says what came of '
        'it, even once the proposal is gone', (tester) async {
      await open(tester, queued: true);

      await confirmIt(tester);
      expect(proposals.calls, isNot(contains('confirm_proposal')));
      expect(
        find.textContaining('“Confirm what happened” is waiting to save'),
        findsOneWidget,
      );
      expect(tester.widget<ButtonStyleButton>(confirmButton).onPressed, isNull);

      unawaited(outbox!.flush(ignoreBackoff: true));
      await tester.pumpAndSettle();

      expect(proposals.calls, contains('confirm_proposal'));
      expect(find.byType(ProposalBar), findsNothing);
      expect(find.textContaining('Your confirm went through'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'OK'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Your confirm went through'), findsNothing);
    });

    testWidgets('confirmed, it stays gone, though a load asked for before '
        'it went through answers with it still open', (tester) async {
      await open(tester, queued: true);
      // Pulled down to load it again: asked now, answered later.
      proposals.hold = Completer();
      unawaited(
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator).first)
            .show(),
      );
      await tester.pump(const Duration(seconds: 1));

      await confirmIt(tester);
      unawaited(outbox!.flush(ignoreBackoff: true));
      await tester.pumpAndSettle();
      expect(find.byType(ProposalBar), findsNothing);

      proposals.hold!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ProposalBar), findsNothing);
    });

    testWidgets('back in the app, the proposal the background task kept '
        'meanwhile shows at once, while it is asked for again', (tester) async {
      await open(tester, hidden: true);
      expect(find.byType(ProposalBar), findsNothing);

      // Fetched in the background meanwhile; the server slow to answer.
      proposals
        ..hidden = false
        ..kept = Proposal.fromJson(proposalJson())
        ..hold = Completer();
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      await tester.pump();
      expect(find.byType(ProposalBar), findsOneWidget);

      proposals.hold!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ProposalBar), findsOneWidget);
    });

    testWidgets('gone as soon as a notice says it was confirmed -- by the '
        'background task, say', (tester) async {
      await open(tester, queued: true);
      expect(find.byType(ProposalBar), findsOneWidget);

      await outbox!.notices!.add(
        ProposalNotice(
          id: 'elsewhere-applied',
          kind: ProposalNoticeKind.applied,
          proposalId: Proposal.fromJson(proposalJson()).id,
          at: now,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProposalBar), findsNothing);
    });

    testWidgets('applied, what it says happened is shown till the day is '
        'loaded again, not the calendar as it was before', (tester) async {
      await open(tester, queued: true);
      expect(find.text('Email'), findsOneWidget);

      // The calendar as the apply left it, loaded slowly.
      events
        ..hold = Completer()
        ..answer = [
          for (final e in calendar())
            if (e.id != 'walk') e,
          Event(
            id: 'email',
            start: at(11, 30),
            end: at(11, 45),
            summary: 'Email, applied',
          ),
        ];
      await outbox!.notices!.add(
        ProposalNotice(
          id: 'elsewhere-applied',
          kind: ProposalNoticeKind.applied,
          proposalId: Proposal.fromJson(proposalJson()).id,
          at: now,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(ProposalBar), findsNothing);
      expect(find.text('Email'), findsOneWidget);

      events.hold!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Email'), findsNothing);
      expect(find.text('Email, applied'), findsOneWidget);
    });

    testWidgets("its through tab extends it: the end's cursor, stepped, "
        'then saved, the stretch added marked', (tester) async {
      await open(
        tester,
        json: {
          ...proposalJson(),
          'through': iso(11),
          'claude_through': iso(11),
        },
      );
      await tester.tap(find.byTooltip('Extend what happened'));
      await tester.pumpAndSettle();
      expect(find.byType(WindowCursorView), findsOneWidget);
      expect(find.text('11:00 AM anchor'), findsOneWidget);
      // Nothing to extend yet.
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Extend'))
            .onPressed,
        isNull,
      );

      await tester.tap(find.byTooltip('Extend it later'));
      await tester.pumpAndSettle();
      expect(find.text('12:00 PM end'), findsOneWidget);
      // No further than now.
      expect(
        tester
            .widget<Material>(
              find.descendant(
                of: find.byTooltip('Extend it later'),
                matching: find.byType(Material),
              ),
            )
            .elevation,
        0,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Extend'));
      await tester.pumpAndSettle();

      expect(proposals.amends.single.through, at(12));
      expect(proposals.amends.single.toJson().keys, ['through']);
      expect(find.byType(WindowCursorView), findsNothing);
      expect(find.text('extended by you'), findsOneWidget);
    });

    testWidgets('asked to run only so far, its through tab says so', (
      tester,
    ) async {
      await open(
        tester,
        json: {
          ...proposalJson(),
          'through': iso(11),
          'requested_through': iso(11),
        },
      );
      final timeline = tester.widget<DayTimeline>(find.byType(DayTimeline));
      expect(timeline.review!.kept, isTrue);
      expect(find.text('only through 11:00 AM'), findsOneWidget);
      expect(find.text('through 11:00 AM'), findsNothing);
    });

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    double y(DateTime time) => timelineOffset(
      time,
      day: at(0),
      dayEnd: DateTime(2026, 10, 1),
      scale: defaultTimelineScale,
    );

    /// Today's timeline: while the box is up, the days either side are
    /// stacked with it.
    final today = find.byKey(ValueKey(('shown', at(0))));

    /// Scrolls today's timeline so 7, the band's start just below it, is
    /// at the top of the view.
    Future<void> toBand(WidgetTester tester) async {
      final scrollable = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            ),
          )
          .first;
      final position = tester.state<ScrollableState>(scrollable).position;
      final top = tester.getTopLeft(scrollable).dy;
      position.jumpTo(
        position.pixels + tester.getTopLeft(today).dy + y(at(7)) - top,
      );
      await tester.pumpAndSettle();
    }

    Future<Event> onCalendar(String id) async => (await events.events(
      at(0),
      DateTime(2026, 10, 1),
    )).firstWhere((e) => e.id == id);

    testWidgets('shows what happened in a band, each change marked, under '
        'a bar to confirm it', (tester) async {
      await open(tester);
      final timeline = tester.widget<DayTimeline>(find.byType(DayTimeline));
      expect(timeline.review!.from.isAtSameMomentAs(at(8)), isTrue);
      expect(timeline.review!.through.isAtSameMomentAs(at(12)), isTrue);
      // The bar, and the band's tab where it starts; its foot.
      expect(find.byType(ProposalBar), findsOneWidget);
      expect(find.text('What happened — to confirm'), findsOneWidget);
      expect(find.text('through 12:00 PM'), findsOneWidget);
      // Each change marked on its event's own line -- its icon, what it
      // is said for accessibility -- not on a line of its own.
      final marks = timeline.marks;
      expect(marks['tea']!.label, 'Moved, was 9:00 AM–10:00 AM · Claude');
      expect(marks['abc123def456c1']!.label, 'New · Claude');
      expect(marks['abc123def456c1']!.icon, Icons.add);
      expect(
        marks['walk']!.label,
        'Cancelled, counts against follow-through · Claude',
      );
      expect(marks['walk']!.icon, Icons.close);
      expect(find.text('Moved, was 9:00 AM–10:00 AM · Claude'), findsNothing);
      expect(find.text('New · Claude'), findsNothing);
      // As the proposal has it, not the calendar.
      final tea = timeline.events.firstWhere((e) => e.id == 'tea');
      expect(tea.start.isAtSameMomentAs(at(9, 15)), isTrue);
      expect(
        timeline.events.firstWhere((e) => e.id == 'walk').isCancelled,
        isTrue,
      );
      // Work's as planned: plain.
      expect(timeline.marks['work']!.label, isNull);
      expect(timeline.marks.containsKey('talk'), isFalse);
      expect(
        tester.widget<ButtonStyleButton>(confirmButton).onPressed,
        isNotNull,
      );
    });

    testWidgets('shows a note under the bar -- the first to review -- '
        'highlighted on the timeline, with what became of it; the arrows go '
        'from note to note, back to the one compacted last time', (
      tester,
    ) async {
      await open(tester);
      List<(ReviewNoteKind, bool)> drawn() => [
        for (final n
            in tester.widget<DayTimeline>(find.byType(DayTimeline)).reviewNotes)
          (n.kind, n.selected),
      ];
      expect(find.textContaining('Tea at last'), findsOneWidget);
      // All of the note, however long: never cut short.
      final text = tester.widget<Text>(find.textContaining('Tea at last'));
      expect(text.maxLines, isNull);
      expect(text.overflow, isNull);
      expect(find.text('Sets the start of Tea'), findsOneWidget);
      expect(find.text('2/4'), findsOneWidget);
      expect(drawn(), [
        (ReviewNoteKind.compacted, false),
        (ReviewNoteKind.setsEdge, true),
        (ReviewNoteKind.annotated, false),
        (ReviewNoteKind.ignored, false),
      ]);
      IconButton arrow(String tooltip) => tester.widget<IconButton>(
        find.widgetWithIcon(
          IconButton,
          tooltip == 'Previous note'
              ? Icons.keyboard_arrow_up
              : Icons.keyboard_arrow_down,
        ),
      );

      // Back to the one compacted last time: there to see, not to change.
      await tester.tap(find.byTooltip('Previous note'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Up'), findsOneWidget);
      expect(find.text('Compacted earlier'), findsOneWidget);
      expect(find.text('1/4'), findsOneWidget);
      expect(drawn().first, (ReviewNoteKind.compacted, true));
      expect(find.byTooltip('What this note is for'), findsNothing);
      expect(arrow('Previous note').onPressed, isNull);

      await tester.tap(find.byTooltip('Next note'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Next note'));
      await tester.pumpAndSettle();
      expect(find.text('Added to “Work”'), findsOneWidget);
      expect(drawn()[2], (ReviewNoteKind.annotated, true));
      await tester.tap(find.byTooltip('Next note'));
      await tester.pumpAndSettle();
      expect(find.text('Left out · Claude'), findsOneWidget);
      expect(find.text('4/4'), findsOneWidget);
      expect(arrow('Next note').onPressed, isNull);
      await tester.tap(find.byTooltip('Previous note'));
      await tester.pumpAndSettle();
      expect(find.text('3/4'), findsOneWidget);
    });

    testWidgets("turned to from Claude's recap, the notes page scrolls the "
        'timeline to the note shown', (tester) async {
      await open(
        tester,
        json: {
          ...proposalJson(),
          'recap': {'overview': 'A quiet morning'},
        },
      );
      // They open on the notes: turned to Claude's recap first.
      await tester.tap(find.text('Claude (1)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('A quiet morning'), findsOneWidget);
      final scrollable = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            ),
          )
          .first;
      final position = tester.state<ScrollableState>(scrollable).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Notes (4)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tea at last'), findsOneWidget);
      // The note shown, at 9:15, in the middle of the view.
      final rect = tester.getRect(scrollable);
      expect(
        tester.getTopLeft(today).dy + y(at(9, 15)),
        moreOrLessEquals(rect.center.dy, epsilon: 4),
      );
    });

    testWidgets("without the proposal's, the note the app was told was "
        'compacted last is there as context', (tester) async {
      final json = proposalJson();
      final timeline = json['timeline']! as Map<String, Object?>;
      await open(
        tester,
        json: {
          ...json,
          'notes': [
            for (final n in json['notes']! as List)
              if ((n as Map)['id'] != 'n0#0') n,
          ],
          'timeline': {
            ...timeline,
            'notes': [
              for (final n in timeline['notes']! as List)
                if ((n as Map)['compacted'] != true) n,
            ],
          },
        },
        notes: InMemoryNotesRepository(
          null,
          CompactionStatus(
            lastCompaction: at(8),
            latestCompacted: Note(
              timestamp: at(7, 40),
              description: 'Kettle on',
              compactionId: 'c-1',
            ),
          ),
        ),
      );
      expect(find.text('2/4'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous note'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Kettle on'), findsOneWidget);
      expect(find.text('Compacted earlier'), findsOneWidget);
    });

    testWidgets("says what a note is for: left out -- still setting its "
        "edge -- put back as Claude had it, added to the event whose edge "
        'it sets, or to another', (tester) async {
      await open(tester);
      Future<void> choose(String choice) async {
        await tester.tap(find.byTooltip('What this note is for'));
        await tester.pumpAndSettle();
        expect(find.text("What's this note for?"), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text(choice),
          100,
          scrollable: find
              .descendant(
                of: find.byType(BottomSheet),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tap(tester, find.text(choice));
      }

      await choose('Leave it out');
      expect(proposals.amends.last.toJson(), {
        'notes': [
          {'note_id': 'n1#1', 'use': 'ignore'},
        ],
      });
      expect(
        find.text('Sets the start of Tea · Left out · you'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<DayTimeline>(find.byType(DayTimeline))
            .reviewNotes[1]
            .kind,
        ReviewNoteKind.ignored,
      );

      await choose('Put it back as Claude had it');
      expect(proposals.amends.last.asPlanned, ['n1#1']);
      expect(find.text('Sets the start of Tea'), findsOneWidget);

      // Naming no event: the one whose edge it sets.
      await choose('Add it to “Tea, 9:15 AM”');
      expect(proposals.amends.last.toJson(), {
        'notes': [
          {'note_id': 'n1#1', 'use': 'annotate'},
        ],
      });
      expect(
        find.text('Sets the start of Tea · Added to “Tea” · you'),
        findsOneWidget,
      );

      await choose('Work, 10:00 AM');
      expect(proposals.amends.last.toJson(), {
        'notes': [
          {'note_id': 'n1#1', 'use': 'annotate', 'event_id': 'work'},
        ],
      });
      expect(
        find.text('Sets the start of Tea · Added to “Work” · you'),
        findsOneWidget,
      );
    });

    testWidgets('asks Claude about a note, in a note for Claude naming it', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byTooltip('What this note is for'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Ask Claude about it'));
      expect(
        find.text('About the 9:15 AM note, “Tea at last”'),
        findsOneWidget,
      );
      await tester.enterText(inDialog(find.byType(TextField)), 'Tea at 9');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave note'));
      await tester.pumpAndSettle();
      final asked = proposals.proposal!.feedback.last;
      expect(
        (asked.text, asked.noteId, asked.eventId),
        ('Tea at 9', 'n1#1', null),
      );
      expect(find.textContaining('Waiting for Claude:'), findsOneWidget);
      expect(tester.widget<ButtonStyleButton>(confirmButton).onPressed, isNull);
    });

    testWidgets("highlights what's changed since the revision last seen", (
      tester,
    ) async {
      await open(
        tester,
        seen: {'abc123def456': 1},
        changed: {
          2: {'tea'},
        },
      );
      final marks = tester.widget<DayTimeline>(find.byType(DayTimeline)).marks;
      expect(marks['tea']!.changed, isTrue);
      expect(marks['work']!.changed, isFalse);
      expect(find.textContaining('· 1 changed'), findsOneWidget);
    });

    testWidgets('an edit to an event in the band edits the proposal, not '
        'the calendar', (tester) async {
      await open(tester);
      await tap(tester, find.text('Work'));
      // The summary's row, not the title.
      await tap(tester, inDialog(find.text('Work')).last);
      await tester.enterText(find.byType(TextField), 'Admin');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(proposals.amends.single.toJson(), {
        'updates': [
          {
            'event': {'id': 'work', 'summary': 'Admin'},
          },
        ],
      });
      expect(proposals.proposal!.event('work')!.summary, 'Admin');
      expect(proposals.proposal!.event('work')!.decidedBy, DecidedBy.user);
      expect((await onCalendar('work')).summary, 'Work');
      expect(
        find.text('Changed in what happened, to confirm.'),
        findsOneWidget,
      );
      expect(find.text('Admin'), findsOneWidget);
      expect(markLabels(tester), contains('Renamed · you'));
    });

    group('an edit of a planned event', () {
      // Reading, after what happened, up to the talk: the proposal moves
      // the talk a quarter hour later, or leaves it as planned.
      final reading = Event(
        id: 'read',
        start: at(13),
        end: at(13, 45),
        summary: 'Reading',
      );
      Map<String, Object?> json({required bool talkMoved, int readEnd = 45}) {
        final base = proposalJson();
        return {
          ...base,
          'events': [
            for (final e in base['events'] as List)
              if ((e as Map)['id'] != 'talk') e,
            {
              'id': 'read',
              'summary': 'Reading',
              'start': iso(13),
              'end': readEnd == 75 ? iso(14, 15) : iso(13, readEnd),
              'status': 'planned',
            },
            if (talkMoved)
              {
                'id': 'talk',
                'summary': 'Talk',
                'start': iso(14, 15),
                'end': iso(15, 15),
                'status': 'adjusted',
                'planned_start': iso(14),
                'planned_end': iso(15),
                'decided_by': 'user',
              }
            else
              {
                'id': 'talk',
                'summary': 'Talk',
                'start': iso(14),
                'end': iso(15),
                'status': 'planned',
              },
          ],
        };
      }

      /// Opens Reading and moves its end [steps] quarter hours later.
      Future<void> later(WidgetTester tester, int steps) async {
        await tap(tester, find.text('Reading'));
        await tap(tester, inDialog(find.byIcon(Icons.schedule)).first);
        for (var i = 0; i < steps; i++) {
          await tap(tester, find.byTooltip('End 15 min later'));
        }
      }

      testWidgets("starting after the proposal's through, it's the "
          "calendar's, whatever it runs into", (tester) async {
        await open(tester, json: json(talkMoved: true), also: [reading]);
        await later(tester, 1);
        await tap(tester, find.text('Save'));

        expect(proposals.amends, isEmpty);
        expect((await onCalendar('read')).end.isAtSameMomentAs(at(14)), isTrue);
      });

      testWidgets('with nothing changed in its way saves to the calendar', (
        tester,
      ) async {
        await open(tester, json: json(talkMoved: false), also: [reading]);
        await later(tester, 1);
        await tap(tester, find.text('Save'));

        expect(proposals.amends, isEmpty);
        expect((await onCalendar('read')).end.isAtSameMomentAs(at(14)), isTrue);
      });

      testWidgets("cancelling one after the proposal's through cancels it on "
          'the calendar', (tester) async {
        await open(
          tester,
          json: json(talkMoved: true, readEnd: 75),
          also: [
            Event(
              id: 'read',
              start: at(13),
              end: at(14, 15),
              summary: 'Reading',
            ),
          ],
        );
        await tap(tester, find.text('Reading'));
        await tap(tester, find.byTooltip('Cancel event'));
        await tap(tester, find.widgetWithText(FilledButton, 'Cancel it'));

        expect(proposals.amends, isEmpty);
        expect([
          for (final e in await events.events(at(0), DateTime(2026, 10, 1)))
            if (e.id == 'read' && !e.isCancelled) e,
        ], isEmpty);
      });
    });

    group("an edit of one of the calendar's events the proposal hasn't", () {
      // A ride across the proposal's end, cancelled in it but still on the
      // calendar till it's confirmed; lunch after it, on the calendar
      // alone.
      final ride = Event(
        id: 'ride',
        start: at(11, 45),
        end: at(12, 30),
        summary: 'Ride',
      );
      final lunch = Event(
        id: 'lunch',
        start: at(12, 30),
        end: at(13),
        summary: 'Lunch',
      );
      Map<String, Object?> json() {
        final base = proposalJson();
        return {
          ...base,
          'events': [
            for (final e in base['events'] as List)
              if ((e as Map)['id'] != 'abc123def456c1') e,
            {
              'id': 'ride',
              'summary': 'Ride',
              'start': iso(11, 45),
              'end': iso(12, 30),
              'status': 'cancelled',
              'decided_by': 'user',
            },
          ],
        };
      }

      /// Opens Lunch and moves its start [steps] quarter hours earlier,
      /// over where the calendar still has the ride.
      Future<void> earlier(WidgetTester tester, [int steps = 3]) async {
        await tap(tester, find.text('Lunch'));
        await tap(tester, inDialog(find.byIcon(Icons.schedule)).first);
        for (var i = 0; i < steps; i++) {
          await tap(tester, find.byTooltip('Start 15 min earlier'));
        }
        await tap(tester, find.text('Save'));
      }

      testWidgets("moved to start before the proposal's through, it's an "
          'edit of the layer, taking it in: only the edge moved', (
        tester,
      ) async {
        await open(tester, json: json(), also: [ride, lunch]);
        await earlier(tester);

        expect(proposals.amends.single.toJson(), {
          'updates': [
            {
              'event': {'id': 'lunch', 'start': iso(11, 45)},
            },
          ],
        });
        expect(
          proposals.proposal!
              .event('lunch')!
              .start
              .isAtSameMomentAs(at(11, 45)),
          isTrue,
        );
        expect(
          (await onCalendar('lunch')).start.isAtSameMomentAs(at(12, 30)),
          isTrue,
        );
        expect(
          find.text('Changed in what happened, to confirm.'),
          findsOneWidget,
        );
      });

      testWidgets('queued, it shows as taken in till it saves', (tester) async {
        await open(tester, json: json(), also: [ride, lunch], queued: true);
        await earlier(tester);

        expect(proposals.amends, isEmpty);
        final waiting = outbox!.pending.single;
        expect(waiting.edits.takenIn.single.id, 'lunch');
        // Kept so, as it waits.
        expect(
          PendingEventWrite.fromJson(waiting.toJson()).edits.takenIn.single.id,
          'lunch',
        );
        final shown = waiting.projectProposal(Proposal.fromJson(json()));
        expect(
          shown.event('lunch')!.start.isAtSameMomentAs(at(11, 45)),
          isTrue,
        );
        expect(
          shown.event('lunch')!.plannedStart!.isAtSameMomentAs(at(12, 30)),
          isTrue,
        );
        // Not sent with it.
        expect(waiting.edits.toJson().containsKey('taken_in'), isFalse);

        unawaited(outbox!.flush(ignoreBackoff: true));
        await tester.pumpAndSettle();
        expect(proposals.amends.single.toJson(), {
          'updates': [
            {
              'event': {'id': 'lunch', 'start': iso(11, 45)},
            },
          ],
        });
      });

      testWidgets("moved a quarter hour earlier, still after the proposal's "
          "through, it's the calendar's", (tester) async {
        await open(tester, json: json(), also: [ride, lunch]);
        await earlier(tester, 1);

        expect(proposals.amends, isEmpty);
        expect(
          (await onCalendar('lunch')).start.isAtSameMomentAs(at(12, 15)),
          isTrue,
        );
      });
    });

    group('the proposal as a layer over the calendar', () {
      // A gym session before tea, on the calendar alone.
      final gym = Event(
        id: 'gym',
        start: at(8, 15),
        end: at(8, 45),
        summary: 'Gym',
      );

      /// Long-presses Tea and drags it up an hour, over the gym session:
      /// 8:15 to 9.
      Future<void> teaOverGym(WidgetTester tester) async {
        // The box pulses while it runs over an event: never settled.
        Future<void> frames() async {
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        await toBand(tester);
        await tester.longPress(find.text('Tea'));
        await tester.pumpAndSettle();
        await holdAndDrag(
          tester,
          find.byTooltip(RegExp(r'^Hold and drag to move the event')),
          const Offset(0, -60 * defaultTimelineScale),
        );
        await frames();
        await tester.tap(find.byTooltip('Move it here'));
        await frames();
      }

      testWidgets('a move in the layer sends only that: what it runs right '
          'over is asked about, and covered, not cancelled', (tester) async {
        await open(tester, also: [gym]);
        await teaOverGym(tester);

        // Asked as a cancel is: it counts, this once.
        expect(find.text('Cancel an event to make room?'), findsOneWidget);
        await tester.tap(find.byType(SwitchListTile));
        await tester.pump();
        await tester.tap(find.text('Cancel it'));
        await tester.pumpAndSettle();

        // On the hour's grid: from 8.
        expect(proposals.amends.single.toJson(), {
          'updates': [
            {
              'event': {'id': 'tea', 'start': iso(8), 'end': iso(8, 45)},
            },
          ],
          'follow_through': [
            {'event_id': 'gym', 'counts_against_follow_through': true},
          ],
        });
        // The gym session's covered by it, and still on the calendar.
        final covered = proposals.proposal!.event('gym')!;
        expect(covered.covered, isTrue);
        expect(covered.coveredBy, 'tea');
        expect(covered.countsAgainstFollowThrough, isTrue);
        expect(proposals.proposal!.cancels.map((e) => e.id), contains('gym'));
        expect((await onCalendar('gym')).isCancelled, isFalse);
        expect(
          find.text('Moved in what happened, to confirm. It covers 1 event.'),
          findsOneWidget,
        );
        expect(
          markLabels(tester),
          contains('Covered by Tea, counts against follow-through'),
        );
      });

      testWidgets('queued, what a move in the layer covers is worked out to '
          'show it', (tester) async {
        await open(tester, also: [gym], queued: true);
        await teaOverGym(tester);
        await tester.tap(find.text('Cancel it'));
        await tester.pumpAndSettle();

        final waiting = outbox!.pending.single;
        expect(waiting.edits.followThrough.single, (
          eventId: 'gym',
          countsAgainstFollowThrough: false,
        ));
        final shown = waiting.projectProposal(
          Proposal.fromJson(proposalJson()),
        );
        expect(shown.event('gym')!.covered, isTrue);
        expect(shown.event('gym')!.countsAgainstFollowThrough, isFalse);
        expect(shown.event('tea')!.start.isAtSameMomentAs(at(8)), isTrue);
      });

      /// [proposalJson] with Work decided by Claude, on schedule, and
      /// Dinner after it decided too -- from 11 to 11:30, planned later --
      /// the walk cancelled and no email: two decided events end to end.
      /// With [tea], Tea from 8:30 to 9:45.
      Map<String, Object?> decided({(int, int, int, int)? tea}) {
        final base = proposalJson();
        return {
          ...base,
          'events': [
            for (final e in base['events'] as List)
              if ((e as Map)['id'] == 'tea' && tea != null)
                {...e, 'start': iso(tea.$1, tea.$2), 'end': iso(tea.$3, tea.$4)}
              else if (e['id'] == 'work')
                {...e, 'decided_by': 'claude'}
              else if (e['id'] != 'abc123def456c1')
                e,
            {
              'id': 'dinner',
              'summary': 'Dinner',
              'start': iso(11),
              'end': iso(11, 30),
              'status': 'adjusted',
              'planned_start': iso(11, 30),
              'planned_end': iso(12),
              'decided_by': 'claude',
            },
          ],
        };
      }

      final dinner = Event(
        id: 'dinner',
        start: at(11, 30),
        end: at(12),
        summary: 'Dinner',
      );

      /// Long-presses Work and stretches it a step, an hour: [later], to
      /// noon; else from 9.
      Future<void> stretchWork(WidgetTester tester, {bool later = true}) async {
        Future<void> frames() async {
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        await toBand(tester);
        await tester.longPress(find.text('Work'));
        await tester.pumpAndSettle();
        final stretch = find.byTooltip(
          later ? 'Stretch it later' : 'Stretch it earlier',
        );
        await tester.ensureVisible(stretch.last);
        await frames();
        await tester.tap(stretch.last);
        await frames();
        await tester.tap(find.byTooltip('Move it here'));
        await frames();
      }

      testWidgets('stretched over an event the proposal decided, room is made '
          'for it: cancelled, as the follow-through dialog said, in the '
          'same amend', (tester) async {
        await open(tester, json: decided(), also: [dinner]);
        await stretchWork(tester);

        expect(find.text('Cancel an event to make room?'), findsOneWidget);
        await tester.tap(find.byType(SwitchListTile));
        await tester.pump();
        await tester.tap(find.text('Cancel it'));
        await tester.pumpAndSettle();

        expect(proposals.amends.single.toJson(), {
          'updates': [
            {
              'event': {'id': 'work', 'end': iso(12)},
            },
          ],
          'cancels': [
            {'event_id': 'dinner', 'counts_against_follow_through': true},
          ],
        });
        // Saved: the proposal took it.
        final proposal = proposals.proposal!;
        expect(proposal.event('work')!.end.isAtSameMomentAs(at(12)), isTrue);
        expect(proposal.event('dinner')!.status, ProposalEventStatus.cancelled);
        expect(proposal.event('dinner')!.countsAgainstFollowThrough, isTrue);
        expect(proposal.event('dinner')!.covered, isFalse);
      });

      testWidgets('queued, the cancel of a decided event it covers is shown '
          'till it saves', (tester) async {
        await open(tester, json: decided(), also: [dinner], queued: true);
        await stretchWork(tester);
        await tester.tap(find.text('Cancel it'));
        await tester.pumpAndSettle();

        final waiting = outbox!.pending.single;
        expect(waiting.edits.cancels.single, (
          eventId: 'dinner',
          countsAgainstFollowThrough: false,
        ));
        final shown = waiting.projectProposal(Proposal.fromJson(decided()));
        expect(shown.event('dinner')!.status, ProposalEventStatus.cancelled);
        expect(shown.event('work')!.end.isAtSameMomentAs(at(12)), isTrue);
      });

      testWidgets('stretched partly over an event the proposal decided, '
          'it is trimmed: only the edge that moves', (tester) async {
        await open(tester, json: decided(tea: (8, 30, 9, 45)));
        await stretchWork(tester, later: false);

        expect(find.text('Cancel an event to make room?'), findsNothing);
        expect(proposals.amends.single.toJson(), {
          'updates': [
            {
              'event': {'id': 'work', 'start': iso(9)},
            },
            {
              'event': {'id': 'tea', 'end': iso(9)},
            },
          ],
        });
        final tea = proposals.proposal!.event('tea')!;
        expect(tea.start.isAtSameMomentAs(at(8, 30)), isTrue);
        expect(tea.end.isAtSameMomentAs(at(9)), isTrue);
      });

      test('the proposals in memory refuse two decided events that '
          'overlap, as the server does', () async {
        final proposals = _Proposals(Proposal.fromJson(decided()));
        await expectLater(
          proposals.amend(
            proposals.proposal!,
            ProposalEdits(
              updates: [
                {
                  'event': {'id': 'work', 'end': iso(12)},
                },
              ],
            ),
          ),
          throwsA(isA<McpException>()),
        );
      });

      testWidgets('an edge moved in the layer is sent alone, nothing made '
          'room for', (tester) async {
        await open(tester);
        await tap(tester, find.text('Work'));
        await tap(tester, inDialog(find.byIcon(Icons.schedule)).first);
        await tap(tester, find.byTooltip('End 15 min later'));
        await tap(tester, find.text('Save'));

        expect(proposals.amends.single.toJson(), {
          'updates': [
            {
              'event': {'id': 'work', 'end': iso(11, 15)},
            },
          ],
        });
      });

      testWidgets("one the layer decided isn't moved out of it -- to start "
          "at or after its through -- as that would drop what's decided of "
          'it: the box stays up', (tester) async {
        await open(tester);
        await toBand(tester);
        await tester.longPress(find.text('Tea'));
        await tester.pumpAndSettle();
        // From 9:15 to noon, on the hour's grid: its through.
        await dragBox(tester, const Duration(hours: 3));
        await tester.tap(find.byTooltip('Move it here'));
        await tester.pumpAndSettle();

        expect(find.text("Couldn't move it"), findsOneWidget);
        expect(
          find.textContaining('“Tea” is in what happened, to confirm'),
          findsOneWidget,
        );
        expect(find.text('Try again'), findsNothing);
        expect((await onCalendar('tea')).start.isAtSameMomentAs(at(9)), isTrue);
        expect(proposals.amends, isEmpty);
      });

      testWidgets("moved out of the layer, one it didn't decide is the "
          "calendar's", (tester) async {
        await open(tester);
        await toBand(tester);
        await tester.longPress(find.text('Work'));
        await tester.pumpAndSettle();
        // From 10 to noon: its through.
        await dragBox(tester, const Duration(hours: 2));
        await tester.tap(find.byTooltip('Move it here'));
        await tester.pumpAndSettle();

        expect(
          (await onCalendar('work')).start.isAtSameMomentAs(at(12)),
          isTrue,
        );
        expect(proposals.amends, isEmpty);
      });

      /// [proposalJson] with the layer running past its through: a new
      /// event of the user's, Dance class, from 11:30 to 2:30 -- through
      /// still noon -- cutting the talk to start at 2:30. Later, the user's
      /// older edit of a nap, past the layer's end.
      Map<String, Object?> layered({List<Object?> calendarEdits = const []}) {
        final base = proposalJson();
        return {
          ...base,
          'layer_end': iso(14, 30),
          'calendar_edits': calendarEdits,
          'events': [
            for (final e in base['events'] as List)
              if ((e as Map)['id'] != 'talk' && e['id'] != 'abc123def456c1') e,
            {
              'id': 'abc123def456u1',
              'summary': 'Dance class',
              'start': iso(11, 30),
              'end': iso(14, 30),
              'status': 'new',
              'decided_by': 'user',
            },
            {
              'id': 'talk',
              'summary': 'Talk',
              'start': iso(14, 30),
              'end': iso(15),
              'status': 'adjusted',
              'planned_start': iso(14),
              'planned_end': iso(15),
              'cut_by': 'abc123def456u1',
              'cut_by_summary': 'Dance class',
            },
            {
              'id': 'nap',
              'summary': 'Nap',
              'start': iso(16),
              'end': iso(17),
              'status': 'adjusted',
              'planned_start': iso(16, 30),
              'planned_end': iso(17),
              'decided_by': 'user',
            },
          ],
        };
      }

      final nap = Event(
        id: 'nap',
        start: at(16, 30),
        end: at(17),
        summary: 'Nap',
      );

      testWidgets("the layer's drawn over the calendar to its end, a line at "
          'its through; a cut event at its cut times, marked with what cut '
          "it; past the layer's end, the calendar's", (tester) async {
        await open(tester, json: layered(), also: [nap]);
        final timeline = tester.widget<DayTimeline>(find.byType(DayTimeline));
        expect(timeline.review!.through.isAtSameMomentAs(at(12)), isTrue);
        expect(timeline.review!.layerEnd!.isAtSameMomentAs(at(14, 30)), isTrue);
        expect(find.text('through 12:00 PM'), findsOneWidget);

        final talk = timeline.events.firstWhere((e) => e.id == 'talk');
        expect(talk.start.isAtSameMomentAs(at(14, 30)), isTrue);
        expect(timeline.marks['talk']!.label, 'Cut by Dance class');
        expect(timeline.marks['talk']!.icon, Icons.content_cut);
        // The nap, as the calendar has it.
        final drawn = timeline.events.firstWhere((e) => e.id == 'nap');
        expect(drawn.start.isAtSameMomentAs(at(16, 30)), isTrue);
      });

      testWidgets('an event the layer cuts at its start is highlighted, '
          'asked to be shown, where it starts once cut', (tester) async {
        final requests = StreamController<Event>();
        addTearDown(requests.close);
        await open(tester, json: layered(), showEvents: requests.stream);
        // Short enough that the afternoon can be scrolled near the top.
        tester.view.physicalSize = const Size(800, 700);
        await tester.pumpAndSettle();
        // Asked as the calendar has it: from 2.
        requests.add(Event(id: 'talk', start: at(14), end: at(15)));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        final timeline = tester.widget<DayTimeline>(today.first);
        expect(timeline.highlighted, 'talk');
        final talk = timeline.events.firstWhere((e) => e.id == 'talk');
        expect(talk.start.isAtSameMomentAs(at(14, 30)), isTrue);
        // The ring round it, from its cut start; scrolled to that.
        final ring = find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_Highlight',
        );
        final top = tester.getTopLeft(today.first).dy;
        final ringTop = tester.getTopLeft(ring).dy + 3;
        expect(ringTop, moreOrLessEquals(top + y(at(14, 30)), epsilon: 0.5));
        final scrollable = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              ),
            )
            .first;
        // Scrolled to put its cut start near the top, not its planned one.
        expect(
          tester.state<ScrollableState>(scrollable).position.pixels,
          moreOrLessEquals(y(at(14, 30)) - 48, epsilon: 1),
        );

        // The highlight goes.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      });

      testWidgets('stepped to by key, an event the layer cuts at its start '
          'is focused where it starts once cut', (tester) async {
        await open(tester, json: layered(), hotkeys: Hotkeys());
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();

        final focus = FocusManager.instance.primaryFocus!;
        expect(focus.debugLabel, 'Event talk');
        final top = tester.getTopLeft(today.first).dy;
        expect(
          focus.rect.top,
          moreOrLessEquals(top + y(at(14, 30)), epsilon: 2),
        );
      });

      testWidgets("abandoning it lists the calendar edits made around it, "
          'which stay, and the overlap one is left in', (tester) async {
        await open(
          tester,
          json: layered(
            calendarEdits: [
              {
                'event_id': 'call',
                'summary': 'Call',
                'start': iso(11),
                'end': iso(11, 30),
                'kind': 'freed',
                'overlaps': {
                  'event_id': 'work',
                  'summary': 'Work',
                  'start': iso(10),
                  'end': iso(12),
                },
              },
            ],
          ),
        );
        await tester.tap(
          find.descendant(
            of: find.byType(ProposalBar),
            matching: find.byTooltip('More'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Abandon it'));
        await tester.pumpAndSettle();
        expect(find.text('Abandon it?'), findsOneWidget);
        expect(find.text('Call, 11:00 AM – 11:30 AM, stays.'), findsOneWidget);
        expect(
          find.text('Work (to 12:00 PM) will overlap Call (11:00 AM).'),
          findsOneWidget,
        );
        await tester.tap(find.text('Keep it'));
        await tester.pumpAndSettle();
      });

      testWidgets('a calendar write the server refuses as under the layer '
          "says the server's words", (tester) async {
        await open(tester, json: layered(), also: [nap]);
        const said =
            "Nothing was changed. - 'Nap' (16:15–17:00, as asked) lands "
            "under the open compaction proposal: 'Dance class' runs until "
            '16:30 there. End it earlier in the proposal first '
            '(amend_proposal), then make this change.';
        events.refusal = McpException(
          'Tool update_event failed: $said',
          serverMessage: said,
        );
        expect(isUnderLayerRefusal(events.refusal!), isTrue);
        await tap(tester, find.text('Nap'));
        await tap(tester, inDialog(find.byIcon(Icons.schedule)).first);
        await tap(tester, find.byTooltip('Start 15 min earlier'));
        await tap(tester, find.text('Save'));

        expect(
          find.textContaining("'Dance class' runs until 16:30 there"),
          findsWidgets,
        );
        expect(proposals.amends, isEmpty);
      });
    });

    testWidgets("an event's priority and whole description are "
        'edited in the proposal too', (tester) async {
      await open(tester);
      await tap(tester, find.text('Work'));
      await tap(tester, inDialog(find.text('No priority')));
      await tap(tester, inDialog(find.text('P1')));
      // The description, in a sheet of its own.
      await tap(tester, inDialog(find.text('Add description')));
      await tester.enterText(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        ),
        'Invoices, mostly',
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Done'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(proposals.amends.single.toJson(), {
        'updates': [
          {
            'event': {
              'id': 'work',
              'priority': 1,
              'description': 'Invoices, mostly',
            },
          },
        ],
      });
      final work = proposals.proposal!.event('work')!;
      expect(work.description, 'Invoices, mostly');
      // Drawn at the priority it's given.
      final drawn = tester
          .widget<DayTimeline>(find.byType(DayTimeline))
          .events
          .firstWhere((e) => e.id == 'work');
      expect(drawn.effectivePriority, 1);
    });

    testWidgets("an event's goals are shown and edited in the proposal too", (
      tester,
    ) async {
      final json = proposalJson();
      final events = [
        for (final e in json['events']! as List<Map<String, Object?>>)
          e['id'] == 'work'
              ? {
                  ...e,
                  'goals': [
                    {'goal_id': 'ship', 'minutes': 45},
                  ],
                }
              : e,
      ];
      await open(
        tester,
        json: {...json, 'events': events},
        goals: [
          Goal.fromJson({
            'id': 'ship',
            'title': 'Ship the app',
            'status': 'active',
            'deadline': '2026-12-01',
          }),
          Goal.fromJson({
            'id': 'read',
            'title': 'Read more',
            'status': 'active',
            'deadline': '2026-12-01',
          }),
        ],
      );
      await tap(tester, find.text('Work'));
      expect(inDialog(find.text('Ship the app')), findsOneWidget);
      expect(inDialog(find.text('45m')), findsOneWidget);

      // And Read more.
      await tap(tester, inDialog(find.text('Ship the app')));
      await tap(tester, find.byTooltip('Clear search'));
      await tap(tester, find.text('Read more').last);
      await tap(tester, find.text('Done'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(proposals.amends.single.toJson(), {
        'updates': [
          {
            'event': {
              'id': 'work',
              'goals': [
                {'goal_id': 'ship', 'minutes': 45},
                {'goal_id': 'read'},
              ],
            },
          },
        ],
      });
      expect(proposals.proposal!.event('work')!.goals, const [
        GoalShare('ship', minutes: 45),
        GoalShare('read'),
      ]);
    });

    testWidgets('an edit the proposal refuses stays in the dialog, and the '
        'proposal is loaded again', (tester) async {
      await open(tester);
      proposals.error = McpException(
        'Tool amend_proposal failed: "Admin" and "Walk" would overlap',
      );
      await tap(tester, find.text('Work'));
      await tap(tester, inDialog(find.text('Work')).last);
      await tester.enterText(find.byType(TextField), 'Admin');
      await tester.pumpAndSettle();
      final loads = proposals.calls.where((c) => c == 'get_proposal').length;
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('"Admin" and "Walk" would overlap'),
        findsOneWidget,
      );
      // Still there to fix and save again.
      expect(find.text('Save'), findsOneWidget);
      expect(
        proposals.calls.where((c) => c == 'get_proposal').length,
        loads + 1,
      );
    });

    testWidgets('cancelling one in the band cancels it in the proposal; a '
        'cancelled one can be put back as planned', (tester) async {
      await open(tester);
      await tap(tester, find.text('Walk'));
      expect(find.text('“Walk” didn\'t happen'), findsOneWidget);
      await tester.tap(find.text('Put it back'));
      await tester.pumpAndSettle();
      expect(proposals.amends.single.asPlanned, ['walk']);
      expect(proposals.proposal!.event('walk')!.live, isTrue);
      expect(find.text('Put back as planned.'), findsOneWidget);
    });

    testWidgets('moving an event in the band moves it in the proposal', (
      tester,
    ) async {
      await open(tester);
      await toBand(tester);
      await tester.longPress(find.text('Tea'));
      await tester.pumpAndSettle();
      // Dragged up, from 9:15 to 8.
      await dragBox(tester, const Duration(minutes: -75));
      await tester.tap(find.byTooltip('Move it here'));
      await tester.pumpAndSettle();

      final (id, update) = updateFields(proposals.amends.single.updates.single);
      expect(id, 'tea');
      expect(
        DateTime.parse(update['start'] as String).isAtSameMomentAs(at(8)),
        isTrue,
      );
      expect(
        DateTime.parse(update['end'] as String).isAtSameMomentAs(at(8, 45)),
        isTrue,
      );
      expect((await onCalendar('tea')).start, at(9));
      expect(find.text('Moved in what happened, to confirm.'), findsOneWidget);
    });

    /// Pulls the page down, to load it again.
    Future<void> reload(WidgetTester tester) async {
      unawaited(
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator).first)
            .show(),
      );
      await tester.pumpAndSettle();
    }

    /// Picks [item] from the proposal's bar's menu.
    Future<void> fromMenu(WidgetTester tester, String item) async {
      await tester.tap(
        find.descendant(
          of: find.byType(ProposalBar),
          matching: find.byTooltip('More'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(item));
      await tester.pumpAndSettle();
    }

    Proposal broken() => Proposal.fromJson({
      ...proposalJson(),
      'events': null,
      'problem': 'it no longer plans against the calendar: Work went.',
    });

    testWidgets('one that stops planning is shown as it last planned, why '
        'said at the foot of the page', (tester) async {
      final problem = ProposalProblemStatus();
      addTearDown(problem.dispose);
      await open(tester, problem: problem);
      proposals.asNow = broken();
      await reload(tester);

      expect(find.text('Email'), findsOneWidget);
      expect(find.textContaining('Shown as it last planned'), findsOneWidget);
      expect(problem.problem, contains('Work went.'));
    });

    testWidgets('hidden while it no longer plans, the calendar is shown and '
        'changed; once that fixes it, it shows again', (tester) async {
      await open(tester);
      proposals.asNow = broken();
      await reload(tester);
      await fromMenu(tester, 'Hide proposal');
      expect(find.text('Email'), findsNothing);
      expect(find.text('Hidden · showing the calendar'), findsOneWidget);

      await toBand(tester);
      await tester.longPress(find.text('Tea'));
      await tester.pumpAndSettle();
      await dragBox(tester, const Duration(hours: -1));
      // The calendar's fixed by it: asked again, it plans.
      proposals.asNow = null;
      await tester.tap(find.byTooltip('Move it here'));
      await tester.pumpAndSettle();

      expect(proposals.amends, isEmpty);
      expect((await onCalendar('tea')).start.isAtSameMomentAs(at(8)), isTrue);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Hidden · showing the calendar'), findsNothing);
      // Said once what the move did has been.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.textContaining('plans again'), findsOneWidget);
    });

    testWidgets('hidden while it plans, the calendar is there to see, not '
        'change', (tester) async {
      await open(tester);
      await fromMenu(tester, 'Hide proposal');
      expect(find.text('Email'), findsNothing);

      await tap(tester, find.text('Walk'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('The proposal is hidden'), findsOneWidget);
      await tester.tap(find.text('Show it'));
      await tester.pumpAndSettle();
      expect(find.text('Email'), findsOneWidget);
      expect(proposals.amends, isEmpty);
    });

    testWidgets('one whose apply stopped partway is shown as it is being '
        'applied, with no problem of its own; hidden, nothing changes under '
        'it', (tester) async {
      final problem = ProposalProblemStatus();
      addTearDown(problem.dispose);
      await open(tester, problem: problem);
      // As the server gives one applying: no events, and no problem.
      proposals.asNow = Proposal.fromJson({
        ...proposalJson(state: 'applying'),
        'events': null,
      });
      await reload(tester);

      expect(find.text('Email'), findsOneWidget);
      expect(
        find.textContaining("Shown as it's being applied"),
        findsOneWidget,
      );
      expect(problem.problem, isNull);

      await fromMenu(tester, 'Hide proposal');
      expect(find.text('Email'), findsNothing);
      await tap(tester, find.text('Walk'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('The proposal is hidden'), findsOneWidget);
      expect(proposals.amends, isEmpty);
    });

    testWidgets('moving an event an earlier compaction recorded asks to '
        'change history first', (tester) async {
      // The last compaction ran at 9:30, as tea, from 9, was going on.
      await open(tester, json: {...proposalJson(), 'window_start': iso(9, 30)});
      await toBand(tester);
      await tester.longPress(find.text('Tea'));
      await tester.pumpAndSettle();
      await dragBox(tester, const Duration(minutes: -75));
      await tester.tap(find.byTooltip('Move it here'));
      await tester.pumpAndSettle();

      expect(find.text('Change history?'), findsOneWidget);
      await tester.tap(find.text('Change it'));
      await tester.pumpAndSettle();

      expect(proposals.amends, hasLength(1));
      expect(proposals.allowed.single, isTrue);
    });

    testWidgets(
      "an event a historical note revisits can't be moved, nor is history "
      'asked about',
      (tester) async {
        // The last compaction ran at 10:30; a historical note at 9:30 revisits tea.
        final json = proposalJson();
        await open(
          tester,
          json: {
            ...json,
            'window_start': iso(10, 30),
            'events': [
              for (final e in json['events'] as List)
                if ((e as Map)['id'] == 'tea')
                  {...e, 'start': iso(9), 'revisited': true}
                else
                  e,
            ],
          },
        );
        await toBand(tester);
        await tester.longPress(find.text('Tea'));
        await tester.pumpAndSettle();
        await dragBox(tester, const Duration(minutes: -60));
        await tester.tap(find.byTooltip('Move it here'));
        await tester.pumpAndSettle();

        expect(find.text('Change history?'), findsNothing);
        expect(proposals.amends, isEmpty);
        expect(
          find.textContaining('is an earlier event a historical note revisits'),
          findsOneWidget,
        );
      },
    );

    testWidgets('a new event in the band is made in the proposal', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byTooltip('New event'));
      await tester.pumpAndSettle();
      final startHere = find.byTooltip('Stretch it later');
      await tap(tester, startHere);
      // Dragged whole, from noon to 8.
      await dragBox(tester, const Duration(hours: -4));
      await toBand(tester);
      await tester.tap(find.byTooltip('Continue'));
      await tester.pumpAndSettle();
      await tester.enterText(inDialog(find.byType(TextField)), 'Stretch');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();

      final create = proposals.amends.single.creates.single;
      expect(create['summary'], 'Stretch');
      expect(
        DateTime.parse(create['start'] as String).isAtSameMomentAs(at(8)),
        isTrue,
      );
      expect(
        await events.events(at(0), DateTime(2026, 10, 1)),
        hasLength(calendar().length),
      );
      expect(find.text('Added to what happened, to confirm.'), findsOneWidget);
      expect(markLabels(tester), contains('New · you'));
    });

    testWidgets('an event after the band is the plan: changed on the '
        'calendar', (tester) async {
      await open(tester);
      await tap(tester, find.text('Talk'));
      await tap(tester, inDialog(find.text('Talk')).last);
      await tester.enterText(find.byType(TextField), 'Call');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(proposals.amends, isEmpty);
      expect((await onCalendar('talk')).summary, 'Call');
    });

    testWidgets('a note for Claude waits for Claude: it can\'t be confirmed '
        "until it's answered, or withdrawn", (tester) async {
      await open(
        tester,
        json: proposalJson(
          feedback: [
            {
              'id': 'abc123def456f1',
              'text': 'Tea was later',
              'event_id': 'tea',
              'status': 'answered',
              'reply': 'Moved it to 9:15.',
              'answered_in': 2,
            },
          ],
        ),
      );
      await tap(tester, find.byTooltip('Note for Claude'));
      await tester.tap(find.text('All of it'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Email, 11:30 AM').last);
      await tester.pumpAndSettle();
      await tester.enterText(inDialog(find.byType(TextField)), 'No email');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave note'));
      await tester.pumpAndSettle();

      final note = proposals.proposal!.feedback.last;
      expect((note.text, note.eventId), ('No email', 'abc123def456c1'));
      expect(tester.widget<ButtonStyleButton>(confirmButton).onPressed, isNull);
      expect(find.textContaining('1 note open'), findsOneWidget);

      // Claude's reply beside the note it answers; the open one withdrawn.
      await tap(tester, find.byTooltip('More'));
      await tap(tester, find.text('Notes for Claude (2)'));
      expect(find.text('Moved it to 9:15.'), findsOneWidget);
      expect(find.text('You, on “Tea, 9:15 AM”'), findsOneWidget);
      await tester.tap(find.text('Withdraw'));
      await tester.pumpAndSettle();
      expect(proposals.calls, contains('withdraw_proposal_note'));
      expect(
        tester.widget<ButtonStyleButton>(confirmButton).onPressed,
        isNotNull,
      );
    });

    testWidgets('confirming applies it: the band goes, the calendar is as '
        'it said', (tester) async {
      await open(tester);
      await confirmIt(tester);
      expect(proposals.calls, contains('confirm_proposal'));
      expect(
        find.text('Confirmed: what happened 8:00 AM – 12:00 PM is recorded.'),
        findsOneWidget,
      );
      expect(find.byType(ProposalBar), findsNothing);
      expect(find.text('What happened — to confirm'), findsNothing);
      expect(
        (await onCalendar('tea')).start.isAtSameMomentAs(at(9, 15)),
        isTrue,
      );
      expect(events.deleted, [('walk', false)]);
    });

    testWidgets('rechecked: says what changed, and confirms again', (
      tester,
    ) async {
      await open(tester);
      proposals.onConfirm = (proposal) async {
        proposals.onConfirm = null;
        // The calendar changed: work ends later.
        await proposals.amend(
          proposal,
          ProposalEdits(
            updates: [
              {
                'event': {'id': 'work', 'end': iso(11)},
              },
            ],
          ),
        );
        return ProposalOutcome(
          status: ProposalOutcomeStatus.rechecked,
          message: 'The calendar changed since this was planned.',
          proposal: proposals.proposal,
        );
      };
      await confirmIt(tester);
      expect(find.text('The calendar changed'), findsOneWidget);
      expect(inDialog(find.text('• Work')), findsOneWidget);
      await tester.tap(find.text('Confirm again'));
      await tester.pumpAndSettle();
      expect(
        proposals.calls.where((c) => c == 'confirm_proposal'),
        hasLength(2),
      );
      expect(find.byType(ProposalBar), findsNothing);
      expect(find.text('What happened — to confirm'), findsNothing);
    });

    testWidgets('confirming a revision no longer current loads the current '
        'one, to review', (tester) async {
      await open(tester);
      // Claude revised it meanwhile.
      await proposals.amend(
        proposals.proposal!,
        const ProposalEdits(asPlanned: ['walk']),
      );
      await confirmIt(tester);
      expect(
        find.text(
          'It changed since you looked: this is revision 3. Review it, '
          'then try again.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<DayTimeline>(find.byType(DayTimeline))
            .marks['walk']
            ?.label,
        isNot(contains('Cancelled')),
      );
      expect(find.byType(ProposalBar), findsOneWidget);
    });

    testWidgets('handed to Claude when it no longer plans', (tester) async {
      await open(tester);
      proposals.onConfirm = (proposal) async => ProposalOutcome(
        status: ProposalOutcomeStatus.needsClaude,
        message: 'Work was deleted from the calendar.',
        proposal: proposal,
      );
      await confirmIt(tester);
      expect(find.text('Claude needs to look at it'), findsOneWidget);
      expect(find.text('Work was deleted from the calendar.'), findsOneWidget);
    });

    testWidgets('an apply that stopped partway is retried', (tester) async {
      await open(tester, json: proposalJson(state: 'applying'));
      expect(find.textContaining('stopped partway'), findsOneWidget);
      expect(confirmButton, findsNothing);
      await tap(tester, find.text('Retry'));
      expect(proposals.calls, contains('finish_proposal'));
      expect(find.byType(ProposalBar), findsNothing);
      expect(find.text('What happened — to confirm'), findsNothing);
    });
  });
}

/// In-memory events that can answer slowly, and as the calendar has
/// changed meanwhile.
class _HeldEvents extends InMemoryEventsRepository {
  _HeldEvents(super.events);

  /// While set, [events] answers only once it's done.
  Completer<void>? hold;

  /// While set, what [events] answers from, in place of what it has.
  List<Event>? answer;

  /// While set, what an update is refused with.
  Object? refusal;

  @override
  Future<List<Event>> updateEvent(
    Event event,
    Map<String, Object?> changes, {
    bool allowCompactedChanges = false,
  }) async {
    if (refusal case final refusal?) throw refusal;
    return super.updateEvent(
      event,
      changes,
      allowCompactedChanges: allowCompactedChanges,
    );
  }

  @override
  Future<List<Event>> events(DateTime from, DateTime to) async {
    final had = await super.events(from, to);
    await hold?.future;
    return switch (answer) {
      final answer? => [
        for (final e in answer)
          if (e.start.isBefore(to) && e.end.isAfter(from)) e,
      ],
      null => had,
    };
  }
}

/// An in-memory proposal that records the edits made to it, and can
/// refuse them.
class _Proposals extends InMemoryProposalRepository {
  _Proposals(super.proposal, {super.events, super.changed});

  final amends = <ProposalEdits>[];

  /// Whether each amend was sent with the user's approval to change
  /// history.
  final allowed = <bool>[];
  Object? error;

  /// While set, [current] answers as things stood when it was asked, only
  /// once it's done: a load asked for before something changed.
  Completer<void>? hold;

  /// While set, none is open, as far as [current] says: one not made yet.
  bool hidden = false;

  /// What [cachedCurrent] gives: one kept -- by the background task, say.
  Proposal? kept;

  /// While set, what [current] answers: the proposal as the server has it
  /// now -- one that no longer plans, say.
  Proposal? asNow;

  @override
  Future<Proposal?> current({int? sinceRevision}) async {
    final answer = hidden
        ? null
        : asNow ?? await super.current(sinceRevision: sinceRevision);
    await hold?.future;
    return answer;
  }

  @override
  Future<Proposal?> cachedCurrent() async => kept;

  @override
  Future<Proposal> amend(
    Proposal proposal,
    ProposalEdits edits, {
    bool allowHistory = false,
  }) async {
    if (error case final error?) throw error;
    final amended = await super.amend(proposal, edits);
    amends.add(edits);
    allowed.add(allowHistory);
    return amended;
  }
}

/// [client]'s calls, each its tool's name and arguments.
List<List<Object>> _calls(_Client client) => [
  for (final (name, arguments) in client.calls) [name, arguments],
];

class _Client extends McpClient {
  _Client(this.answer) : super(endpoint: Uri.parse('http://test'));

  final Object? Function(String name, Map<String, Object?> arguments) answer;
  final calls = <(String, Map<String, Object?>)>[];

  @override
  Future<Object?> callTool(
    String name, [
    Map<String, Object?> arguments = const {},
    String? writeId,
  ]) async {
    calls.add((name, arguments));
    return answer(name, arguments);
  }
}
