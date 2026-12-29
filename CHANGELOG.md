# Changelog

Each release's version is in `pubspec.yaml` (the part before the `+`; CI
supplies the build number). Bump it in every pull request that changes the
app, following [semantic versioning](https://semver.org): patch for fixes,
minor for new features, major for changes that break something you rely
on. Add the new version's section here at the same time; CI checks both.

## 7.294.1

- A new goal a proposal adds can be made now even if it names new people
  not settled yet: they're made with it, and the app says so first. The
  save used to be refused, holding up every change after it.

## 7.294.0

- The Goals tab's purposes button shows your purposes: the ongoing goals
  as a tree, each with how many goals, habits and traits serve it, the
  time spent toward it, and its goals done and missed in the last 90
  days. Opened, a purpose lists those goals, habits and traits; one
  nothing serves yet says so. Under them, Unfiled lists what serves no
  purpose yet. The queues leave ongoing goals out.

## 7.293.0

- A goal can be ongoing: a why that never ends, like "Serve others". It
  has no deadline, is never done or missed (only set aside or retired),
  and sits only under another ongoing goal, so your purposes form a tree
  above your dated goals, which take its priority and color. The goal
  editor's Ongoing switch makes a goal so, dropping its deadline.
- Besides its parent, a goal can also serve other goals ("Also serves" in
  the goal editor). Habits and traits can serve a goal too ("Serves" in
  the habit editor, "Why" in the trait editor); a recurring goal's habit
  makes its goals under the goal it serves.
- A goal's page lists what also serves it -- habits, traits and other
  goals -- beside its sub-goals, and the other goals it also serves.

## 7.292.1

- An event just made no longer goes missing from its day for a while
  when the day, asked for again before it was saved, comes back after:
  what's saved is kept over an answer from before it -- an event deleted
  no longer comes back for a while either.

## 7.292.0

- In a browser, the copies of the server's last answers kept for showing
  pages straight away are kept in IndexedDB, which a site may fill far
  more of, rather than in localStorage, whose 5 MB or so is left to
  changes waiting to be saved. What an older version kept there is let
  go, and fetched again as each page is next opened. Android and Windows
  keep theirs as before.

## 7.291.2

- When the browser's storage is full, a change -- deleting an event, say
  -- is still saved: the copies of the server's last answers kept there
  for showing pages straight away are forgotten to make room, and fetched
  again as each page is next opened. Before, "Couldn't save" said the
  quota was exceeded, and trying again failed the same way.

## 7.291.1

- Up and Down in a text field -- a note's, in the quick add sheets and
  every other dialog -- move the cursor a line as it's drawn, a long
  paragraph's wrapped lines each one, in a browser as on Windows and
  Android. In a browser Up no longer jumps to the start of a paragraph
  (or Down to its end). Shift with them selects the same way. On the
  first line Up still goes to the start, and on the last Down to the end.

## 7.291.0

- A proposal Claude was asked to make only so far -- through yesterday,
  say, compacted the next morning -- says so: its band's foot reads
  "only through" its time. Claude's later revisions keep to that time
  rather than running on to now; extending it in the app moves it.
- While one is open, the app no longer waits for the next scheduled
  routine's proposal to run past its time: it won't, until it's
  extended or confirmed.

## 7.290.0

- In a browser (and on Windows), the app no longer checks the server
  every few minutes while it's out of sight -- its tab behind other tabs,
  or its window minimized. Back in sight, it checks at once if a check
  came due meanwhile. A tab left open overnight no longer fetches
  everything again all night.

## 7.289.1

- C on today puts the new event's cursor at now only when now is in view;
  scrolled away from it, the cursor goes in the middle of what's in view,
  as on other days.

## 7.289.0

- Cancelling one event -- from its trash can, or "Cancel event" in its
  details -- asks as cancelling several does: the event listed with its
  switch, starting as a change of plan. J and K (Shift+J, Shift+K, Home
  and End) reach the switch, Enter or Space flips it, Ctrl+Enter cancels
  it and Esc keeps it. In a series, it says the rest of the series stays.
- Asked about one event, the button that backs out says "Keep it".

## 7.288.1

- Cancelling or deleting something that was only given a new version
  elsewhere (its etag), with nothing else about it changed, no longer
  stops to ask: it's sent again to the new version. When it does ask, the
  list of what changed leaves out the etag.

## 7.288.0

- When a goal's expected to start says the day so you can picture it:
  "Starts today, 3:00 PM", "Starts tomorrow (Wed, Nov 25)", or "Starts
  Fri, Nov 27" -- on its tile, on its page, in the queue picker and in a
  waiting queue's first line.

## 7.287.0

- S settles the goal shown on a proposal's Goals page, as its Settle it
  button does; the button shows S as its hotkey, and the hotkey list
  has it.

## 7.286.1

- Shift+K, or End, on the Notes page -- or any list that builds only
  what's near the view -- reaches its last item even when the items
  further on are taller than those shown, rather than stopping on one
  short of it.

## 7.286.0

- The queues on the Goals tab sort by when they start: the active ones
  first, then the rest by the day they're expected to start -- one ready
  now counting as today, and one with no telling when last -- with
  priority deciding among those starting the same day. Branches that
  start together as a goal closes sort the same way.

## 7.285.0

- The Goals tab opens on the queues: every open goal, each in its queue
  -- a goal on its own, a habit's goal, a sub-goal of one inactive, each
  a queue of its own. The tree button shows the goals by status, as
  before. A search shows the queues with a goal that matches.
- Tap a queue's first line to fold it to that line, with how many goals
  it holds; the queues folded stay folded when the app's opened again.
- A queue waiting to start says when it's expected to: "Waiting to start
  · expected Dec 2", going by when what it waits for is due. Or why
  there's no telling: ready but held back, or what it waits for has no
  deadline.
- A queued goal with a long title is no longer cut off at a phone's
  width.

## 7.284.0

- An event the open proposal decided -- Claude's change or your own
  edit -- can't be moved to start after where the proposal ends, by a
  drag or in its dialog. That moved it onto the calendar and dropped what
  had been decided of it: Claude's new name, notes and times, and your
  edits. It's refused, saying so, and stays where it was; move it within
  what happened, or once that's confirmed. Events the proposal didn't
  decide still move onto the calendar as before.

## 7.283.1

- A goal change of your own in a proposal, once changed, can be settled
  again: dated again with "Missed, try again by…", marked otherwise,
  applied now or dropped. Its sheet offered only "Ask Claude about it".

## 7.283.0

- Traits keep techniques: your own ways of developing each, in order.
  A trait's page lists them numbered under its definition, and the trait
  editor adds, moves up and removes them. Saved only when changed, so a
  server from before them still saves the rest.

## 7.282.0

- A goal's Starts field has "In a queue…": it lists each queue in the
  order its goals would start, each with when, and an "Insert here"
  between them and at the end of each branch (or "New branch" behind a
  goal others wait for). Picked, the goal waits for the one ahead of it,
  and the one behind it waits for it, saved with the goal.

## 7.281.0

- Pick a trait to focus on from the head of the day's summary on the
  Events page: the summary shows its icon and its rating of the day, and
  a thin bar between the weather band and the events shows how it rated
  each event -- red below neutral, grey at it, green above it. The pick
  is kept on this device.
  - The day's rating is the trait's rating of that day's events: each
    judgment part's combined as its scoring says (by event or by time),
    the parts as the trait's scoring says. An event with several people
    counts as their mean.
  - Traits without judgments (counts, continuity, follow-through...) rate
    no single event, so show no bars.
- A judgment part can mark one of its ratings as neutral -- the one that
  says nothing either way, such as "nothing came up" -- in the trait
  editor. Without one, the middle of its scale is neutral.

## 7.280.0

- The Goals pane's queue button shows the backlog: each queue of goals
  waiting one after another, under what starts it (an active goal, one
  on hold, or a time), in the order they'd start. Each branch has a rail
  in its first goal's color; a fork names the branches that start
  together; a goal waiting for two says so.
- Hold and drag a goal in the backlog to move it: alone, the queue closes
  up where it was; in front of a queue, it starts and the goal that was
  active waits behind it. Dragging a queue's front or a branch's first
  goal brings everything behind it -- put behind another queue's goal, a
  whole project waits for it.

## 7.279.0

- Queues of goals, groundwork: goals each waiting for the one ahead to
  close are read as a queue (a tree, where two wait for one), and moving
  one in a queue, or a whole queue behind another goal, is one change.
- Marking a goal done, missed or obsolete while it's still queued closes
  the queue up behind it, rather than starting the goal behind it.
- A goal deleted that others wait for is spliced out, as the server now
  does: they wait for what it waited for.

## 7.278.0

- The goals strip above the timeline can hide the day's closed goals --
  done, missed and obsolete ones, and those missed that day: "Hide
  closed" after them tucks them away, and "Show N closed" brings them
  back. Your choice is remembered; until you make one, they're shown.

## 7.277.0

- Dragging only one edge of an event the open proposal's layer had cut
  keeps the other edge where the layer cut it: extending a Sleep the
  commute home had cut short no longer sends it back to its planned
  start, under the commute, where the server refused it. The server
  keeps such an edge the layer's, so it follows what cut it; the app
  shows it so while the change waits to save, and in the offline
  proposal.

## 7.276.0

- An edit of the open proposal's layer that runs into events the
  proposal has decided -- Claude's decisions and your edits, events it
  adds too -- makes room for them in the same amend again, as the server
  refuses two decided events overlapping. Stretching Work over a Dinner
  Claude had decided failed to save, and sat in "Events waiting to
  save".
  - One it covers whole is cancelled, counting against follow-through
    as you said in the dialog that asks. Cancelling one the proposal
    adds drops it.
  - One it runs partly into is trimmed: only the edge that moves.
  - One it falls inside is split, its rest made in the layer.
- That's for a drag or resize, a new event in the layer, and a change of
  times from an event's dialog, which now asks about what it covers
  too. Events the proposal hasn't decided are still left to the layer
  to cut and cover.

## 7.275.0

- The open compaction proposal is a layer over the calendar. An edit goes
  to it if the event starts before its through once edited, and to the
  calendar otherwise. A layer edit sends only the edges and fields you
  changed: the server works out what it cuts and covers, so the app no
  longer sends the room it made around it.
- Moving or creating an event over others in the layer still asks
  whether each one it runs right over counts against follow-through.
  The answers go with the edit: those events are covered, not
  cancelled.
- Moving an event out of the layer, to start at or after through, is a
  calendar edit, and puts back as planned what the layer said of it.
  A calendar edit the server refuses as under the layer says why.
- The layer is drawn from the window's start to its end, which can run
  past through to the end of the event going on then, with a line at
  through. An event it cuts is drawn at its cut times, marked "Cut by"
  what cut it. Past the layer's end, events are the calendar's.
- Events the layer covers are listed with the cancels, "Covered by" what
  covers it. Flipping whether one counts sends only that answer.
- An event asked to be shown, from the home screen, say, is highlighted
  and scrolled to where the layer has it: one it cuts, at its cut start.
- Edits waiting to save show what they cut and cover, worked out
  locally.
- The "Abandon it?" dialog lists your calendar edits made around the
  layer, which stay, and any overlap one will be left in.

## 7.274.0

- Guided review: arrows by Next, or Confirm, go back and on, as P and
  N do -- reviewed or not. Each is greyed out with nowhere to go;
  holding Ctrl shows P and N on them.

## 7.273.0

- Guided review by key: N goes on to the thing after what's shown,
  reviewed or not, so stepping back with P or Shift+N and on again
  with N goes through each in turn. Before, N skipped to the next not
  yet reviewed. At the last, N says so.
- M goes to the next thing not yet reviewed, as Next does and N did;
  holding Ctrl shows M on Next. From a page that isn't reviewed --
  follow-through, say -- N picks up there too.

## 7.272.0

- Asked whether cancelling an event counts against follow-through, J
  and K go from one event's switch to the next, and Enter or Space flips
  it. Ctrl+Enter cancels them, as the cancel button does; holding Ctrl
  shows it there.
- In that dialog, holding Ctrl shows each switch's digit (1-9) in full:
  before, the edge of the list cut the badges off.

## 7.271.0

- While a proposal is open, an edit that runs into an event it changed --
  one it cancelled or moved, still on the calendar where it was planned
  till the proposal's confirmed -- is made in the proposal, even past the
  proposal's end: the calendar's events the edit changes are taken into
  it, and shown so straight away. Before, it went to the calendar, which
  refused it for overlapping the event the proposal had taken away. An
  edit reaching too far outside the proposal to be made in it says to
  confirm the proposal first, before anything's saved.

## 7.270.0

- A trait's stories are written in Markdown: what they did, and why it's
  the trait, are drawn with their bold, italics, lists and links -- on
  the trait's page and in a proposal's stories -- and the story editor
  says so under each. Where a story is a line, in an event's summary or
  asking to delete it, its marks are dropped.

## 7.269.0

- Shift+J and Shift+K go to the first and last item, as Home and End
  do: in lists, menus, the Plan page's panes and the day's events. In
  the goal editor, all four go to its first or last section.
- On the Events page, J and K start from the first (J) or last (K)
  event in view, not the one happening now.
- The event J and K highlight has the app's focus, so only one thing is
  highlighted at a time: G, then J, leaves the goal for the event. Tab
  goes through the events too, and J and K go on from the one it's on.

## 7.268.0

- A story's "Who did it" is picked in the people picker -- searched,
  one person, Self or community; a plain circle can't do it -- rather
  than scrolled to in a list. It's optional: with no one picked, who did
  it is said in words, under it.

## 7.267.0

- Confirming a proposal asks first, from either Confirm: what confirming
  does, and how much of it isn't yet reviewed, by section. Confirm, or
  Ctrl+Enter, goes ahead; Back, Esc or U doesn't. Confirm again, after
  the calendar changed, isn't asked twice.
- On the Events page, Ctrl+Enter confirms the open proposal -- asked
  first -- or says why it can't be. Holding Ctrl shows it on Confirm.

## 7.266.0

- Guided review by key, on the Events page: N goes to the next thing to
  review, as Next does, and P or Shift+N back to the one before. Once
  all has been reviewed, N says so and confirms nothing: confirming
  stays its button. Holding Ctrl shows N on Next.

## 7.265.0

- Guided review: while a proposal has things to review, Next sits where
  Confirm was, always in the same place, and steps to the next note,
  goal, addition, story, fact summary or point Claude's unsure of not
  yet reviewed. Once all have been, Next becomes Confirm; a smaller
  Confirm at the bar's other end confirms without stepping through.
- Under the bar, each section's progress: a segment for each thing in
  it, filled once it's been shown. Tap a section to go to the first one
  in it not yet reviewed. What's been reviewed is kept for the proposal,
  and something Claude changes is to review again.
- The proposal's bar and details are at the top of the panels above the
  timeline. While it's reviewed, the day's summary, weather, all-day
  events and goals due fold into one line, which shows them again, so
  what's reviewed has the room to be seen whole.

## 7.264.0

- A proposal's details are in review order: Notes, Goals, Added,
  Stories, Claude, Facts, then Follow-through -- and open on its notes.
- The stories it adds, and the trait fact summaries it rewrites, are
  pages of their own, stepped through as the others are: a story by its
  trait's icon, who did it and what, the event it's at, changed or
  dropped from its buttons; a fact by whose and which, and what it adds
  -- tapped, it's shown whole beside what it is now.
- A chip by the proposal's window counts what Claude is unsure of, and
  goes to the first.

## 7.263.0

- A compaction proposal shows the stories of traits done well it adds
  once it's confirmed: its bar counts them, and its menu's "Stories it
  adds" lists each -- its trait's icon and name, when, who, what they
  did, why, and the event it's at. Each can be changed, or dropped
  (`trait_examples` on `amend_proposal`); a proposal without any shows
  none. An event a proposed story is at shows its trait's icon while the
  proposal's open, and confirming loads the stories again.

## 7.262.0

- A trait keeps stories: examples of you or someone else embodying it
  well. At the foot of its page, "Stories" lists them newest first --
  when, who (someone in People, or someone else, in words), what they
  did, why it's the trait, and the event it happened at, which opens --
  and "Story" adds one; each is edited or deleted from its menu. The
  server keeps them (`get_trait_examples` and the tools beside it); one
  without them shows none.
- An event a story happened at shows its trait's icon, as one a judgment
  rated top does; its dialog lists the stories at it, each by its trait's
  icon. They load with the traits, and again once a proposal is
  confirmed.

## 7.261.0

- A trait can have an icon: on its page, the image button's "Import .svg
  icon" makes an SVG file its icon -- drawn in one colour, so its fills
  and strokes are made `currentColor`, and anything the server won't keep
  (scripts, styles, pictures, links) is left out -- and "Remove icon"
  takes it off. One that still can't be an icon isn't saved, and why is
  said. The server keeps it (`icon` on `update_trait`).
- A trait's icon shows beside its name: in the traits list, on its page,
  in its history and breakdown, in a person's trait scores, and where a
  person's or habit's traits are picked.
- An event shows the icons of the traits it marks -- those a judgment of
  you gave its top rating -- after its title on Events, where there's
  room beside it, and in its dialog, under what happened.

## 7.260.1

- On Events, a goal closed after its deadline -- an overdue one marked
  done, missed or obsolete -- shows as closed on the goals due strip both
  on the day it was due and on the day it closed; it had dropped out of
  sight on the day it closed.

## 7.260.0

- On Events, the goals due strip and the day's summary show the open
  proposal's goal changes as made, as its events are shown: a goal it
  marks missed and tries again, or closes, isn't overdue while it waits
  to be confirmed -- nor while an edit applying one waits to save.
- Confirming a proposal loads the goals again, so a goal it changed no
  longer shows as it was until its page is refreshed; so does an edit
  applying a goal change, once it's saved.

## 7.259.0

- The home screen goals widget's goal button is left of its note button,
  as the calendar's are.

## 7.258.0

- The home screen goals widget's header matches the calendar's: its
  "Goals" title is the same size, and its note and goal buttons are the
  calendar's full-size ones, easier to hit. It's a little taller, so five
  goals fit in two cells, where six did.

## 7.257.0

- The home screen goals widget has a button for a new note, to the left
  of its button for a new goal, with a gap between them that doesn't
  take taps, so it's plain which one you're pressing.

## 7.256.0

- The app opens on Events, instead of Notes.

## 7.255.0

- The quick New goal sheet adds inactive goals: its Due / Starts toggle
  (I, for the keyboard) switches between an active goal due on the day,
  today to begin with, and an inactive one that starts on the day,
  tomorrow to begin with, and is due by the end of that day. Its draft
  keeps which it is, and More carries it on to the full New goal page.

## 7.254.0

- On a goal's page, I opens "Deactivate until…", for the keyboard.
- Ctrl+Enter presses the main button of more dialogs, even from a text
  field: "Deactivate until" and "For how long", the time picker, a goal's
  status note and its open sub-goals, "When is it due?", the fact dialogs,
  "Make the goal now", the Google event sheet, an error sheet's "Try
  again", and confirmations that are safe to take back. Those that delete
  or discard something are still clicked.
- The circadian page's date picker is the app's own, so J, K and Enter
  work in it as they do elsewhere.

## 7.253.0

- Deactivating a goal until after its deadline, or setting that in its
  editor, now says so, since a goal can't start once its deadline has
  passed and would stay inactive. It asks whether to make it due a while
  after it starts (a week to begin with), pick another date, or leave
  the deadline as it is.

## 7.252.0

- An event's people, locations, actions and goals are all listed alike:
  one to a line, with a chip on the right saying how much of the event
  each takes -- tapped, it sets that -- and then its icon, which opens
  its page. Tapping anywhere else in the row opens the picker. Those an
  event is for say "for" before their name; those it's with say nothing
  more. Each location with a map location or link has its own button at
  the end of its line, and a location typed for the event alone is on a
  line of its own. An action's icon, in its color, replaces its diamond.

## 7.251.0

- "Missed, try again by" a date after the goal's parent is due now asks
  what to do, rather than failing: extend the parent (each goal above it
  that's due too soon, listed, with what becomes of it -- one whose own
  deadline has passed is recorded as missed and tried again), move the
  goal out, to the top level or under a goal due late enough, or pick
  another date. On a goal's page and the overdue strip, in a proposal's
  review -- where it's kept with the change and made when that is, so
  dropping the change leaves the parent alone -- and when a deadline's
  edited. In a review it needs a server with `retry_fit`.

## 7.250.0

- A link in a description -- a goal's, a habit's, an event's -- opens a
  menu when it's held, or clicked with the right mouse button: "Open
  link", or "Copy link address", which copies it and says so. A link
  into the app copies as written (`goal:move`), to paste into another
  description. In text that can be selected, holding a link opens its
  menu rather than selecting it.

## 7.249.0

- Markdown's tables are drawn as tables: in Claude's recap, and in a
  goal's, a habit's or an event's description. The header row is bold
  on a tint, and the cells sit in a grid of thin lines, each column
  aligned as written. A column is as wide as its widest cell, up to a
  limit past which its cells wrap, and a table too wide for the screen
  scrolls across. A long description with a table is cut off behind
  "More" as any long one is. As plain text, a table is a row a line,
  its cells between bars.
- Task lists' items (`- [x] done`, `- [ ] not yet`) show a box, ticked
  or not, before their text. Claude's recap reads the rest of GitHub's
  Markdown too: strikethrough, and web addresses as links.

## 7.248.0

- An event's or a series' actions are only ever the ones set on it: one
  never given actions no longer shows its label's action, marked "from
  its label", as its own. The server no longer infers them, and every
  event that had them inferred has them saved.

## 7.247.2

- An event split to make room for a new one keeps its actions in the
  part split off, when they came from its label: they're saved on the
  new part as its own, rather than lost. The part split off keeps its
  goals, time zone and description's format too.

## 7.247.1

- Sliding between days on the Events timeline, the times over the dim
  and bright windows stay put, as the rest of the times do, rather than
  sliding with the day over a second copy of themselves.

## 7.247.0

- The dim and bright windows' tint on the Events timeline is under the
  priority or weather band, the events' bars and the times, which are
  drawn over it at full strength rather than washed by it.

## 7.246.0

- A recurring goal's habit's page shows its goal as a tile that opens on
  everything each of its goals is made with: when they're made, their
  title, priority, expected time, people, description, definition of
  done, the hints for telling their events, and the goal rate's span.
- The habit editor shows its goal as a tile, like a sub-goal's, opening
  its fields on a page of their own; picking "A recurring goal" for a new
  habit opens that page right away.

## 7.245.0

- An event's dialog, and a series', shows the time zone it's kept in --
  "New York (EST, UTC−5)", or the calendar's -- and, when its clock there
  reads differently from yours, its times there too. Tapping it picks
  another, searched by place or name, and whether it keeps its time of
  day there (6pm in London) or its moment (11pm in London). A series
  then asks, as for other changes, whether that's for all its events or
  this and following ones; its events follow the new zone's daylight
  saving from then on.

## 7.244.0

- The dim and bright windows either side of the temperature minimum are
  plain to see on the Events timeline on a day full of events: their
  tint is stronger and runs across the time column too, which no event
  covers, and the minimum's line is thicker. Zoomed in, where "now" and
  "last compacted" are labeled, each window is labeled "avoid light" or
  "seek light" just inside its top and its bottom.

## 7.243.0

- A recurring goal's habit shows its chain of sub-goals on its page, in
  the order they come due: each one's expected time, when it's due and
  when it starts, measured from its goal's deadline, opening on its
  priority, people, description and definition of done. Its goals list
  only the goals themselves, each with how many of its sub-goals are done.
- The habit's editor edits the chain: add a sub-goal, change one or
  remove it (the others stop waiting for it). Each is due some time
  before its goal, and starts with it or waits: until a time before its
  goal's deadline, for others to close, then the next day or a while
  later, held while other goals are active. It has the rest of a goal's
  fields too. A chain that waits for itself, or a sub-goal expected to
  take longer than its goal, is caught before it's saved.
- The habit's editor also sets its goals' priority and expected time.

## 7.242.0

- A habit's recurring goal can have a chain of sub-goals, made under each
  of its goals with their deadlines set before the goal's (shopping two
  days before a dinner, say): saving the habit in the app keeps them,
  and a sub-goal done doesn't count as its goal done in the goal rate.
- A goal can wait to start until a time before its parent's deadline --
  "A week before its parent is due" -- following the parent as it
  moves. The app shows it among what the goal waits for, and when it's
  expected to start.

## 7.241.0

- The Events timeline shades the hours either side of your temperature
  minimum, worked out from when you last said you woke naturally: a
  faint cool tint in the dim window before it, when light and exercise
  shift your schedule later, and a faint warm one in the bright window
  after it, when they hold it or shift it earlier. A line marks the
  minimum, labeled "temp min" when zoomed in. The dim window that starts
  the evening before is drawn on that evening.
- Settings has a Circadian rhythm page: when you wake naturally now,
  with the minimum and windows that come from it; a day and time (today,
  to start with), with an optional note, to say when you woke naturally,
  in place of what was said of that day; how wide the windows are, to
  change; and what you've said before, newest first. The demo has a
  wake time, so it shows the shading.
- With a server from before this, nothing changes.

## 7.240.1

- On Android, the background task, stopped by Android while it's saving
  a change -- as it is when the app comes back to the front -- finishes
  that change before it stops, and saves no more. It used to be shut
  down partway: a change the server had already saved stayed waiting,
  shown as being sent, and held up those after it until it was sent
  again, minutes later.
- "Sending, by the background task…" goes once the background task has
  had two minutes to say how sending went, without anything else
  changing, rather than staying until something did.

## 7.240.0

- Picking a goal's deadline or start day can give it a time of day too:
  "Add a time" under the calendar, or I, asks for one (5 PM to start
  with for a deadline, 9 AM for a start), shown beside the day, to
  change or take off. That's in the New goal sheet, the goal editor,
  "From a day…" in Starts, "Try again by", "When is it due?", and
  activating a goal Claude proposed. A New goal draft keeps its time.

## 7.239.0

- Tagging an event that's still to come with an inactive goal, and
  choosing Activate, leaves the goal inactive and waiting for the event
  to start, as "Deactivate until" would, rather than marking it active
  with a start in the future -- which then kept it from being
  deactivated. An event under way or past still activates it from when
  it started, never dated later than now.
- Activating a goal, by hand or when what it waits for comes, no longer
  activates the inactive goals it's under: they stay inactive, as an
  active goal under an inactive one already could.

## 7.238.3

- An inactive goal due today, or overdue, on the Events page's goals
  strip is just outlined, with an hourglass, not filled as if it were
  active; overdue ones keep the red outline.

## 7.238.2

- On the Events page, the goal pill that keys have focus on has a ring
  round it in the theme's color, a little way out from its own outline,
  so it's easy to see which one Tab is on; the "+N later" pill gets one
  too.

## 7.238.1

- Tab on the Events page's goals goes from pill to pill in the order
  they're shown, even after they've been re-sorted -- by a change to a
  parent goal's priority, say -- rather than the order they first had

## 7.238.0

- The Events timeline zooms with a trackpad's pinch, and with Ctrl and
  the mouse wheel, around the pointer, as a pinch on a touchscreen
  already did; in the web app these zoom the timeline, not the page. The
  wheel alone still scrolls it.

## 7.237.0

- A goal's page has its parent under its title: tapped, it opens the
  parent's page, and Move… beside it puts the goal under another goal or
  at the top level. A top-level goal's says so, with a button to put it
  under one. Tab gets to them; J and K still go only through its
  sub-goals.

## 7.236.0

- The Plan page's Goals pane lists every goal, sub-goals too, as a tree:
  each indented under the goal it's under, as actions are under their
  groups. Its search finds goals at any depth, each shown under the
  goals it's under, and those show whatever their status, so a match
  always sits on its path. Held and dragged, a goal moves among those
  beside it, what's under it going with it.

## 7.235.0

- On the Events page, G goes to the day's goals in the strip over the
  timeline, O to the goals overdue, and U to the upcoming ones -- the
  strip shown first, if it's collapsed, or saying there are none. There,
  Tab and Shift+Tab go from goal to goal, round all of them; Enter
  opens the one with focus, and Esc leaves them.

## 7.234.0

- A description -- a goal's, its definition of done, a habit's note, an
  event's -- can link into the app: to a goal, a habit, a person, a
  circle, an action or a location, by id, as any link is written
  (`[Sam](person:sam)` in Markdown, `<a href="goal:move">` in HTML) or
  just bare in plain text (`goal:move`). The link is drawn with the icon
  of what it names and, where its text is only the id (or there's
  none), its current name, so a rename never leaves it stale. Tapped,
  a goal's, a habit's, a person's or a circle's page opens; an action
  or a location, having no page, opens in its dialog, as its pane opens
  it. One the app hasn't got says so.
- The text editor's **Link** picks a goal, a habit, a person or circle,
  an action or a location and puts a link to it where the cursor is,
  written as the format is; in Markdown or HTML, text selected becomes
  the link's.

## 7.233.0

- J and K find a list further down or up the page, not only one near
  the view: on a goal's page with a long description, J scrolls down
  to its first sub-goal and highlights it; on a habit's, person's or
  circle's page, to its trait scores.

## 7.232.0

- The goal editor has hotkeys, while no text field has focus. J and K
  highlight the next section and the one before, and Enter goes into
  the one highlighted: its text selected, its editor opened, or its
  first button. D goes to Deadline, and D again, within a second, picks
  its date; S goes to Starts, and S again picks a day it starts from. P
  goes to Priority, and W picks its people, who it's with and for. E
  puts the cursor in Expected time, its text selected, and H in the
  attribution hints. D, then E edits the description, and D, then O the
  definition of done. Holding Ctrl shows them on the sections.

## 7.231.0

- Every date picker is the one the Events page's D opens, keys and
  all: a goal's deadline and its retry, when a goal starts, an event's
  day and when it stops repeating, a proposal's due date, and a
  property's date.
- Enter goes with the day picked too, as Ctrl+Enter does -- except on
  a button or a day that Tab went to, which Enter presses.

## 7.230.0

- On the Events page, D picks a day to go to, as the date in the title
  does. The date picker is at home on a keyboard: J and K pick the next
  day and the one before, on into the next month or back into the one
  before; H and L go a month back and on; the arrows go a day or a
  week; T picks today; and Ctrl+Enter goes with the day picked, as OK
  does. E types the date instead, shown selected to type over, and
  Enter goes with it.
- The cursor goes back to the text field it was in once the app has
  focus again, after another window or browser tab had it. A browser
  closed the field's input as its window lost focus, so it was let go
  of, and nothing put it back.

## 7.229.0

- The web app stays signed in. It no longer holds its tokens at all:
  the sign-in ends at the server's `/session`, which keeps them sealed
  in an HttpOnly cookie the browser sends with every request and the
  server refreshes itself, so a page reload no longer means signing in
  again. A sign-in lasts 7 days unused, and each use extends it. Needs
  a server with `SESSION_SECRET` set, and the app served from the same
  site as the server; for an older server, build with
  `--dart-define=SESSION_COOKIE=false`. The Pages build takes the
  path it's served under from Pages itself, so a custom domain needs
  no change to the workflow.

## 7.228.0

- A recurring goal's habit edits its goals' description, in the format
  picked, beside their definition of done. Changed, it goes with the
  goals made from then on; one already made keeps its own, edited on
  its page.

## 7.227.0

- The goal picker opened from an event searches for its summary at
  once, with Any on, so the goals it names come first.
- With Any on, a picker's search skips common words like "the", "a" and
  "with", a possessive "'s" and punctuation: "Sam, lunch?" finds
  "Sam's place".

## 7.226.0

- A goal's description and definition of done, a habit's note and an
  event's description can each be written as plain text, Markdown or
  HTML. Pick the format above the text as you edit it; the preview and
  every place that shows it follow it. New text starts as plain text.
  Text without a format reads as before: HTML if it has tags, else plain
  text. Claude writes Markdown and says so. Needs a server with text
  formats (time-tracking-google-calendar-mcp#318).

## 7.225.2

- The goals are loaded again once a change to them reaches the server, so
  what the server made of it shows without a reload: the goals waiting
  on one closed made active, a deadline measured from when one started,
  and the history as the server stamped it.

## 7.225.1

- A goal's status changed on its page shows in its history at once, with
  its note, rather than only once the change reached the server and the
  page was reloaded.

## 7.225.0

- An event's color is its primary action's only if that action, or a
  group it's in, was given one. Otherwise it's the color given to the
  first of its goals that has one (its own or a parent's), or else its
  priority's, which now takes in its goals too. So an event with a P2
  action and a P1 goal, neither colored, is P1's color, as the band
  beside it says. Needs the server's chosen_color; with an older server,
  events keep their actions' colors.

## 7.224.1

- An event's priority, when it hasn't one of its own, is the highest of
  its actions' and its goals' (a goal with none counts as P3); its
  dialog says "From actions & goals". Needs the server's matching
  change.

## 7.224.0

- On Events, an event's actions and then its goals sit side by side
  while they fit on a line, each after its diamond or target, rather
  than one to a line, so more of them show.

## 7.223.0

- G opens an event's goals, in its dialog, as A opens its actions. Held
  Ctrl shows G by them, and ? lists it.

## 7.222.0

- R presses the page's refresh button, spinning it till it's done, as
  pulling the page down does on Android -- on a page without one, it
  pulls the page down. In the browser, it's the page's own refresh:
  the browser's reload signs you out. Held Ctrl shows R on the button.
- The now line on Events moves as each minute starts, while the page is
  open, not only when something else redraws it.
- In the browser, where nothing runs in the background, the app checks
  the server for what's new while its tab is open: every 5 minutes, and
  a while after each time Claude's routines run, fetching what's shown
  afresh -- not while a dialog is open, but once it's closed. The
  weather is fetched every 15 minutes while it's on.
- Background updates, in the browser, warns that the tab must be kept
  open, and has its own settings: how often to check (or not to), and
  how long after each routine -- when it checks next, and when it last
  did -- in place of saying its settings are only for Android. It says
  the weather's fetched every 15 minutes, with no setting for it.

## 7.221.0

- A goal's "Deactivate until" (and its editor's Starts) has a "For a
  while…" chip: a length of time in days and hours, typed ("1d 3h") or
  stepped a day or an hour at a time, and it waits until then -- the
  same time of day that many days on, then those hours.
- Lengths of time can be in days and hours: written "8d 3h", not "1w
  1d 3h", with steppers a day and an hour at a time.

## 7.220.0

- The quick New action sheet has a Note field (hotkey O), as the full
  dialog has, so an action's note can be set without going on to More.
- An action's group picker -- in the quick New action sheet and the
  full action dialog -- can add a group, as the location group picker
  can: type its name and tap "Add group", and it opens in the quick New
  group sheet (its own group picker can add one in turn), then it's
  picked.

## 7.219.0

- A goal can have a color of its own, picked on its page's editor as
  an action's is. A sub-goal with none takes its nearest parent's that
  has one, and a goal with none up its tree its priority's, as before.
  Its page says where its color comes from, and the due strip's pills
  and the home screen goals widget's bars are colored by it.
- Marking a goal done, missed or obsolete no longer suggests "Why,
  say" in its note field.

## 7.218.1

- A goal closed before its deadline shows among the goals due on Events
  on the day it closed, not the day it was due: one due Saturday and
  done Monday shows on Monday. One closed after its deadline still shows
  on the day it was due.

## 7.218.0

- The home screen goals widget has a bar beside each goal in its color,
  as the calendar's events have: the color of the priority that applies
  to it -- its own, or its nearest parent's -- as the app's lists color
  it. A color of a goal's own, and one inherited from its parent, as
  actions have, are to come.
- The widget's Medium text size is a little smaller: 1.4 times Small,
  not 1.5.
- A goal tapped on the home screen goals opens its page from the goals
  the app has, or kept from the last time the server answered, without
  waiting on a fetch: with no connection, or a slow one, the tap had
  opened Plan's Goals alone, the page only once the server answered, if
  it did. Plan's Goals shows the kept goals, too, when a fetch fails.

## 7.217.0

- The home screen goals widget's text size is a setting, in the widget's
  settings under its title's place: Small, as it has been, with six
  goals in two cells; Medium, one and a half times that; or Large,
  twice, the rows growing with the text, and when each goal is due
  growing half as much, to leave its title the room. The header stays
  as it is. A goal due today at a time now shows just the time, as a
  calendar does, since any other day's is named.
- The home screen calendar has no padding above or below its header and
  days, as the goals widget hasn't, so its days have the room.

## 7.216.0

- The people on a goal's page are chips now, under With and For: tap a
  person's to go straight to their page, or a circle's to its page.
  Someone the app doesn't know is still named, just not tappable.

## 7.215.1

- The home screen goals widget's goal button sits in its top right
  corner, 6dp from the sides, where it had been 24dp in from the right:
  the header runs to the widget's edge, and the button's tap target is
  narrower. The goals and the "Goals" title keep their 12dp from the
  sides.

## 7.215.0

- The home screen goals widget fits six goals in its two cells: no
  padding above or below, a header 28dp high, and rows of 19dp with the
  title at 12sp and when it's due at 11sp, where four rows of larger
  text fit before.

## 7.214.0

- A goal's page has its title as its first field, above its status, in
  full and wrapping over as many lines as it needs. The bar still has it
  too, with its parent's under it, but there it's often cut short on a
  phone.

## 7.213.0

- A Goals widget for the Android home screen, beside the calendar: every
  active goal, the soonest due first, each with when it's due -- "Today",
  "Tomorrow", a weekday within the week, or the date, and its time if it
  has one -- the overdue ones' in red. Its button opens the New goal
  sheet, as the goal button does; tapping a goal opens its page in the
  app, and "Goals" the Plan page's Goals. The app keeps it up to date as
  the goals change, in the background too, and it's drawn again as each
  falls due and at midnight, so the days' names keep up. Its header is
  thinner than the calendar's, to leave the goals the room; like the
  calendar's, it can go at the bottom, from the widget's settings.

## 7.212.0

- Marking a goal done, missed or obsolete asks for a note to keep with the
  change -- why it's done, say -- in the dialog that asks what becomes of
  its open sub-goals, or one of its own when there are none; left blank,
  the goal closes as before, and Enter in the note closes it too. The note
  is kept on the goal's history entry (the server's new `note` on a status
  change, sent as an update's `status_note`), shown on the goal's page
  with when it closed and in its history, where a pencil on each entry
  adds or changes a note, or takes it off. Sub-goals closed along with
  the goal get no note.

## 7.211.1

- The home screen calendar no longer keeps listing a goal closed in the
  app, under the day it was due, after the background refresh has drawn
  it. The refresh draws the calendar from the goals as the server has
  them, which can still have one the app has closed, as its change is on
  its way; and the app, finding its own calendar as it last drew it, left
  the refresh's. The app now compares with what is kept for the calendar,
  whichever drew it, and the refresh draws it with the changes on their
  way made, as the app does.

## 7.211.0

- In an event's Details, changing its start or end no longer saves the
  new times straight away with every other event kept out of their way,
  which refused any that would overlap one. Saving now puts the event's
  box up at the new times on the timeline, as pressing and holding the
  event does, the events in its way to keep, push or cancel from the
  lists as usual, and "Move it here" moves it; a hint under the times
  says so as they're edited. Whatever else was changed with them is
  saved at once.

## 7.210.2

- On the day the clocks fall back, J and K once more move a cursor on the
  timeline to the grid's next line, earlier or later. After the repeated
  hour, both had jumped it an hour later: the grid's lines were counted
  from midnight by the time since it, which runs an hour ahead of the
  clock that day, and then placed by the clock. They're now counted by
  the clock as well.

## 7.210.1

- A goal change applied from a compaction proposal shows on the Goals
  pane, a goal's page and a habit's page open at the time, not only once
  they next load: the goals loaded again after it are announced to every
  page showing them, as a change made in the app is.

## 7.210.0

- A compaction proposal's Goals tab now shows every goal the proposal
  concerns, not only those it changes: each goal with the events tagged
  with it in what happened (and their shares), so the tags can be checked
  -- a goal closed in the window, or one marked done, that nothing is
  tagged with says "No events tagged", which is where the work on it went
  unrecorded. Its button lists the tagged events, to go to one, or tags
  another event with the goal, picked from what happened. On the Goals
  tab, the events tagged with the goal shown are outlined on the timeline,
  and a changed event whose goals the proposal sets is marked "New goals".

## 7.209.1

- A goal marked done (or changed any other way) no longer slips back to
  how it was for a moment after being saved: the saved change was let go
  of as soon as anything else was fetched -- the notes or actions, say --
  even while the goals asked for before it were still on their way, so a
  reply from before the change could show the goal without it until the
  goals were next loaded. A saved change now stays shown until the goals
  themselves have been fetched again since it was saved; the same holds
  for habits, traits, people, circles, locations and travel times.

## 7.209.0

- In a compaction proposal, what it does to an event -- new, moved,
  cancelled -- no longer takes a line of its own under the event's
  summary, so each event fits its time in one line where there's no
  room for more: a new, cancelled or revisited one has its icon before
  its summary, one changed since you looked its dot, and what was done
  is said for accessibility. A change waiting to save is marked by its
  cloud icon the same way.

## 7.208.0

- A habit's page says what's built on it: "Builds to", after "Built
  on", lists the habits whose foundations name it, each opening its
  page, tapped.

## 7.207.0

- A habit's page opens what it names: each of a recurring goal's
  habit's goals opens the goal's page, with a chevron, and each habit
  it's built on opens that habit's page, tapped.

## 7.206.0

- A recurring goal's goal's page opens its habit's: "From the habit ..."
  has a chevron, as a person's habit's page has to their page.

## 7.205.0

- A community is a subject in its own right, as a person is. It has
  traits of its own -- which apply to it, with its own parts for any,
  picked in the circle dialog as a person's are, shown for a community
  alone -- and its summary of each trait fact, edited there once it's
  made and sent beside it, as a person's are. A plain circle takes
  neither: it stands for its people, scored as they are.
- A community is scored by its own traits and the judgments made under
  its own id, over the events naming it, never by its members; so is
  its habit. A plain circle's habit is still its people's, combined.
  Its time together is the events naming it, not its members'.
- A community's page is a person's: its own relationship health, its
  traits' scores, each with what it keeps about it (and its own prompts
  for a fact, set from there), its history, the timeline of the events
  naming it (all of them loaded on request), and the events the user
  cancelled that count against its follow-through -- its people a
  roster. On the People pane, its health and trend are its own, and its
  facts are searched. A judgment under a community's id is named for it
  wherever judgments are shown.

## 7.204.0

- A recurring goal's habit's definition of done and note are HTML, as a
  goal's are: the habit editor shows each as it reads, tapped to edit on
  a page of its own, and the habit's page shows its note formatted.

## 7.203.0

- A circle is one of two kinds, set as it's made and never changed: a
  plain circle, which stands for its people, or a community -- a team, a
  club -- which stands for itself, a subject of its own. The circle
  dialog has the switch, read-only once it's made; a community takes no
  scoring, its score being its own. A plain circle is shown as a ring,
  a community as three people: in the pickers, on the People pane and a
  circle's page, and on the habit graph and a habit's page.
- An event's facts and a goal can name a circle, with or for: the Who
  sheet, the New goal sheet, the goal editor and the recurring-goal
  editor offer the circles among the people, marked by kind, and a
  plain circle's chip picks which of its people it leaves out ("Family
  (except Ulyssie)", as the timeline says it). Wherever who an event or
  goal was with or for is named -- event tiles, the event dialog, the
  proposal's timeline, goal pages, a person's history -- a circle is
  named, with its except.
- Scoring, a person's history and their time together count an event
  naming a plain circle they're in as theirs, unless its except leaves
  them out; a community named is never taken for its members.

## 7.202.1

- Events no longer read whether they're the day's last sleep, which the
  server no longer sends.

## 7.202.0

- Circles are rows among the people on the People pane, sorted with them,
  each with its health, its people's time together and the last time you
  saw any of them. Tapping one opens its page: its health, time together,
  habits, the open goals with its people, and its people, each opening
  theirs. A circle's habit page opens it too.
- The person button on the Habits pane picks from the people picker:
  searched, with people and circles as rows, shown all together or only
  people or only circles, and a person or circle can be added from it.
- A person's circles are picked from the same picker, circles only, in
  the New person sheet and on their page, where a circle can be added.

## 7.201.0

- Tapping the person on a person's habit page opens their page, to tweak
  their traits there.

## 7.200.1

- An edit of an event that runs into one the open proposal changed -- its
  new times overlapping an event moved, added or cancelled in what
  happened, where the proposal has it or the calendar does -- edits the
  proposal, to confirm with it, rather than the calendar, which would
  refuse it for overlapping where the proposal moved that event from.
  So does a cancel of one, a new event made over one, and room made
  around one, from the summary, the details, the move box or the cursor.
  Edits of untouched events after what happened still save straight to
  the calendar.

## 7.200.0

- A trait part can score when things happen: a schedule. Each day it's
  on, its window (from and to, crossing midnight if need be) scores 100
  if an event of its action starts in it, or ends in it -- or, measuring
  what's covered, the share of it the events cover, with slack forgiven
  (an hour for lunch, say). The part scores the mean of those days over
  its last 7 (or however many it says). Its editor picks the times, the
  measure, the days and, for what's covered, the slack.

## 7.199.0

- A recurring goal can be quarterly (from January, April, July or
  October) or yearly, as well as daily, weekly or monthly.
- Its goal rate counts back further for shorter periods by default: 7
  days, 6 weeks, 4 months, 4 quarters or 2 years. The editor's count
  follows the period picked till you type your own.

## 7.198.1

- A change to a person's place on the habit graph made in an older
  version, and still waiting to be sent, no longer fails to save: people
  are on the graph by their habits, so it's let go of.

## 7.198.0

- People are on the habit graph only by their habits: a person is no
  longer put on it by themselves, nor taken off it from the Habits
  pane, and what a habit is built on is picked from habits alone.

## 7.197.0

- A recurring goal's habit shows its goal in place of an action -- in
  the Habits pane ("A goal each week") and on its page, which lists its
  goals, newest first, each done, missed or tried again. A goal made
  from a habit says so on its page.

## 7.196.0

- A new habit can be about a recurring goal in place of an action: pick
  its period (day, week or month), what done looks like, which events
  are its, and how many periods its goal rate counts.

## 7.195.0

- A habit can be a recurring goal's: the server makes a goal for each
  day, week (Sunday to Saturday) or month, and tries a missed one again
  through the next. Such a habit is scored by its goal rate -- how many
  of its last periods (6 by default) had its goal done -- and judged on
  the events tagged with its goals.

## 7.194.0

- A habit can be a person's or a circle's: some of their traits, as
  they're scored for them, on the habit graph -- so being reliable for
  someone can sit in a layer under the rest of the relationship. The
  person button on the Habits pane adds one (in place of putting people
  on the graph), as does "Add habit" on a person's page and under a
  circle picked on the People pane. It's named for them and its traits
  ("Sam · Reliable", "Sam · except Reliable") until you name it, and so
  again whenever its traits change; with all but two or fewer traits
  picked, traits added later are on it too. A circle's combines its
  people as the circle's scoring says.

## 7.193.0

- The Plan page's tabs are Goals, Habits, Traits and Library
  (who/what/where): People, Actions and Locations are together in the
  Library, picked by a switch at its top, which remembers the one last
  shown. W goes to the Library; P, A and L straight to its sections.

## 7.192.0

- The traits have a pane of their own on the Plan page, Traits (be),
  with Self at the top: their health, its trend, and a way to their
  page.
- The People pane is everyone and every circle, with the search, sort
  and archived toggle that "All people and circles" had; that button
  and its page are gone.

## 7.191.0

- People are no longer prioritized, nor habits starred: the stars on a
  person's or habit's page and editor, and "Prioritize" in a person's
  menu, are gone. The People pane's People section has "+" and "All
  people and circles"; the Habits graph sorts each layer by name. To
  keep someone in front, put them on the Habits graph.

## 7.190.0

- A goal's page has "Deactivate until…" in its Status line, and its menu,
  while it's active: it's made inactive, waiting for what's picked -- a
  goal to close, a day, the next day after, or while other goals are
  active -- before it's activated again.

## 7.189.0

- A goal waiting to be activated says when it starts, on the Goals page
  and among a goal's sub-goals: "Starts Nov 2" when it's expected to --
  by the deadline of the goal it waits for, say -- or, ready, "Ready to
  start" or what holds it back; or else the goals it still waits for,
  "Starts after “Draft the plan” closes, the next day".

## 7.188.1

- The goals-due strip gives the first seven upcoming goals a pill each
  -- by priority, then deadline -- and counts the rest on "+N later",
  rather than giving a pill to those due within a week: a high-priority
  goal due further out no longer comes after lower-priority ones.

## 7.188.0

- The goals-due strip shows a goal waiting to be activated on the days
  it's expected to have started by: today or a day ahead, from when it's
  expected to start until it's due, in a dashed outline with an
  hourglass, saying when it starts and when it's due. A goal waiting
  until Monday, due Friday, shows from Monday to Thursday, and as due on
  Friday; one waiting on another moves as that one's deadline does --
  tried again later, say.
- The sample data has a goal waiting on another.

## 7.187.0

- Goals can be chained. An inactive goal's edit page has a Starts
  section: the goals it waits to close and the days it waits for, then,
  if wanted, the next day, and a hold while enough other goals are
  active (any priority, its own or higher, exactly its own, or P0-P2 or
  higher). The server activates it once they've come.
- A goal's deadline can be measured from when it starts, or from another
  goal's deadline, as well as a date or its parent's: picked on its edit
  page, and shown on its page ("1w after it starts").
- A goal's page says what it waits for and when it's expected to start
  (or that it's held back), lists the goals that start after it, and
  its menu has Add next goal…: a new inactive goal under the same
  parent, waiting for it, due a week after it starts.
- The Goals pane marks a goal that's waiting with an hourglass,
  "Waiting", and when it's expected to start.
- Closing a goal that others wait for says which of them are now
  active, and shows them so at once.

## 7.186.0

- Goals follow the server's new deadlines: each one's deadline is what
  the server works out (its `due`), and what it's measured from -- the
  parent's deadline, the goal's start, or another goal's -- is read and
  written as the server now takes it. A goal can also wait to be
  activated (`activate_when`), with when it's expected to be
  (`expected_start`); the app keeps both, ready for the pages that
  will show them.
- An active goal may sit under an inactive one: deactivating a goal no
  longer deactivates its sub-goals, and moving an active goal under an
  inactive one leaves it active. Activating a goal still activates its
  inactive parents.
- An inactive goal needs a deadline too -- a date, or one measured from
  its parent's or its start -- as the server now asks.

## 7.185.1

- The goals-due strip's upcoming goals are listed strictly by priority,
  then by deadline -- soonest first, to the time of day -- not by the
  order goals were dragged into on a day.

## 7.185.0

- The goals-due strip above the events timeline lists the upcoming goals
  too -- active, due after the day shown -- just outlined in their
  priority's color, each saying when it's due: by priority, then the day
  due. Those due within a week of the day get a pill each; the rest are
  counted on a "+N later" pill that lists them. On a past day, it's what
  was upcoming then, as each goal's history had it.

## 7.184.0

- The events timeline's summary turns from its actions to its time by
  top-level goal -- each event's time toward the top-level goals it's
  for, its sub-goals' counted toward theirs, as the Goals pane splits it
  -- where it showed top-level actions.

## 7.183.0

- An event's Goals picker also offers the goals closed after the event
  started -- a goal made and done the same day, say -- faded, with their
  status beside them.

## 7.182.0

- An event's Goals picker has an Add goal row, as the New goal sheet's
  Under picker does: it adds the goal, named as it's typed, in a New goal
  sheet over it, due on the day the event starts to start with -- or that
  sheet's More, the full New goal page -- and picks it.

## 7.181.1

- The New goal sheet's priority chip reads just "(P3)" for a top-level
  goal left at no priority, instead of "None (P3)".

## 7.181.0

- The New goal sheet's Under picker has an Add goal row: it adds the goal
  to go under, named as it's typed, in a New goal sheet of its own over
  it, due on the same day to start with -- or that sheet's More, the full
  New goal page -- and picks it. That sheet's Under picker can add one in
  turn, each sheet stacked over the last.

## 7.180.0

- The New goal sheet has no Definition of done field. A chip beside the
  goal it goes under sets its priority (P picks it): its parent's to begin
  with, or one of its own. The draft keeps it, and More carries it over.

## 7.179.0

- On a goal's page, D marks it done, M marks it missed, and T marks it
  missed to try again -- whenever it can be, its button shown or not.
  Holding Ctrl shows each letter on its button.

## 7.178.0

- A location group picker -- in the New location sheet, and the location
  and location group dialogs -- has an Add location group row, as the
  location picker has Add location: it adds one, named as it's typed, in
  a quick New location group sheet (its name, note and the group it's
  inside, which can be a new one too), and picks it. With no groups yet,
  the picker shows, so the first can be added.

## 7.177.0

- A goal's page and its edit page lay its fields out alike, in the same
  order and under the same labels, its title and path in the bar of
  each. Its page now shows its priority -- its own, or where it's
  inherited from -- and how its deadline follows its parent's, and says
  every field, even one with nothing in it ("None", "No one"). Who it's
  with and for are one People row on both.

## 7.176.0

- Turning a compaction proposal's details to Notes, Follow-through or
  Added scrolls the timeline to the note or cancel shown, or to where
  what's added is first used -- as stepping through them does.

## 7.175.0

- The Events page's goal pills are in each goal's priority color -- its
  own, or the nearest parent's: filled while open, outlined once done,
  missed or obsolete. An overdue one keeps a red outline.

## 7.174.0

- The New goal sheet's With and For pickers can add someone new, as the
  Events page's can: "Add person" opens the quick New person sheet (with
  More, for the full page), named as you typed, and picks them.

## 7.173.0

- A goal's page shows the "Missed, try again…" button for every open
  goal -- active or inactive -- with a deadline, not only once the
  deadline has passed, so it can be missed and given a new day early.

## 7.172.1

- The New goal sheet's With and For chips sit on the same line as the
  goal it goes under, at the right: With at the far right, and For just
  left of it. Where they don't fit beside it, they go under it, still at
  the right.

## 7.172.0

- New people, locations and actions are added in a quick sheet over the
  bottom of the screen, as notes and goals are: a person's name, context
  and circles; a location's name, hint, map location and group; an
  action's name and group. A person's and an action's More button goes on
  in the full page or dialog with what's typed. If adding fails, the
  sheet stays open, saying why, to try again. This applies everywhere
  they're added: the People, Locations and Plan pages, the Events page's
  pickers, and an event's facts.
- In a proposal, Make it now opens the same sheet for a person, location
  or action Claude adds, starting as Claude has it, so a new location can
  be put in its group (and given a map location) as it's made. Needs the
  server's `amend_proposal` to take an addition's `fields`.

## 7.171.1

- The Events page's goals-due strip shows overdue goals only on today,
  not on days ahead, and calls a goal overdue only once its day is
  before today: one due later this week no longer shows as overdue when
  looking at a day after it.

## 7.171.0

- A compaction proposal's changes to goals you already have -- marked
  done from a note that says so, missed when a deadline passed in its
  window, or obsolete -- are shown on a Goals page of the proposal's
  details on the Events page, one at a time, each with the goal, what the
  change marks it, where the goal sits and the note it came from. Tap one
  to settle it before confirming: apply it now, drop it (the goal is left
  alone), change it to done, missed or obsolete, or to missed and tried
  again by a day you pick, or ask Claude about it. A settled change says
  so, and a dropped or changed one can be put back as Claude proposed it.
  Claude's recap can cite a goal change, and its chip goes to it. The rest
  are made when the proposal is confirmed; if the goals refuse one by
  then, confirming says so.

## 7.170.0

- The New goal sheet asks who the goal is done with and who it's for:
  a With row and a For row of chips under the goal it goes under, each
  adding a person with a tap (searching for the title's words, as the
  parent is picked) and taking one off with a tap on their chip. No one
  is in both: picking them for one takes them off the other. They're
  kept in the draft like the rest, and More carries them to the full New
  goal page. The rows are there only where there are people to pick
  from.

## 7.169.0

- The Events page's goals-due strip offers what an overdue goal's page
  does: hold its pill (or right-click it) for "Mark done", "Mark missed"
  and "Missed, try again…". A tap still opens the goal. And a day keeps a
  greyed, struck-through pill for each goal missed from it, saying so and,
  if the goal's open, by when it's being tried again; tapping it opens the
  goal.

## 7.168.0

- A goal you didn't get to by its deadline can be missed and tried
  again: "Missed, try again…" on its page (in its menu, and beside its
  status once it's overdue) picks the new day, and records the miss --
  with the deadline it missed -- in the goal's history, which now says
  what each change was due by. The goal stays as it was, active or
  inactive. Its page and its tile say how many times it's been missed.

## 7.167.0

- Open goals whose deadline has passed stay on the Events page's goals-due
  strip, in an Overdue group after the day's own goals, until they're done
  or retargeted: each pill names the goal and the day it was due, in red,
  and opens the goal as the others do. The collapsed line counts them too
  ("2 goals due, 1 overdue"). Only on today and later; a past day shows
  just what was due on it.

## 7.166.0

- A note placed on an earlier day of the Events page says so: the New
  note sheet's time names the date whenever it isn't today (still just
  the time for today's). Going to another day while a note's cursor is
  up takes the cursor along, at the same time of day.

## 7.165.0

- A notepad button left of the Events page's "+" writes a note at a
  time of your choosing: it puts up a cursor in the middle of what's in
  view -- dragged, or stepped with its "−" and "+", or J and K -- and
  ✓ (or Enter) opens the New note sheet at the cursor's time. ✕ (or Esc) puts it away. While it's
  placed, the event the cursor's in is ringed.

## 7.164.0

- A note you add for a time that's already been compacted is marked
  historical in the notes list. The next proposal revisits the event it was written
  for: its bar names each event it revisits, with the date, and tapping
  that goes to it, marked "Revisited". What happened at it can change in
  the proposal, and it's judged again once you confirm; its times can't,
  and moving or cancelling it says so. Needs the server to revisit
  historical notes; with an older one, nothing changes.

## 7.163.1

- The home screen calendar's goals stay up to date while the app's
  closed: the background fetch gets the goals along with everything
  else, rather than showing the ones from the app's last run.
- Coming back to the app asks for the goals again, so the goals due
  above the timeline, and on the home screen calendar, show changes
  made elsewhere -- by Claude, say -- without opening another page.
- The background fetch gets the traits' scoring defaults too, so the
  scores shown as the app opens use the latest.

## 7.163.0

- A goal can name the people it's done with and the people it's for.
  Pick them under People on the goal's edit page; they show on the goal's
  page. A person's page lists the open goals done with them or for them.
- Compaction can propose a goal when your notes say you want to do
  something longer term, or that you told someone you would. The goal
  names who it's with or for, and shows under Added in review. It starts
  inactive. The play button on its strip makes it an active goal now,
  due on the day you pick. The sheet also lets you make it inactive, say
  it's a goal you already have, or drop it.

## 7.162.0

- A person can have their own prompts for a trait's fact. On their
  page, the tune button beside each fact's summary edits them. Each
  prompt can use the trait's, replace it, or add to it, and the undo
  button goes back to the trait's.
- A fact whose prompts are their own says so above its summary.
  Compaction rewrites the summary to fit the next time an event is with
  or for them.

## 7.161.1

- Opening a note to edit it puts the cursor at the end of its
  description, ready to type.

## 7.161.0

- The Diagnostics page's Server pane ends with what the server found
  changed outside it lately: the newest three, each in brief (what
  changed, when, and whether it was put back), and a button to the
  usual "Changes outside the server" page of them all.

## 7.160.0

- The quick New goal sheet sets the goal it goes under, its description
  and its definition of done. Its "Top level" chip opens a goal picker
  that starts searching for the title typed so far, selected to type
  over, matching any of its words. More carries all of it on to the full
  New goal page, and the draft keeps it.

## 7.159.0

- On the Events page, each open goal due that day with an expected
  time says what's left of it in its pill: "3h 40m left", or "1h over"
  once it's past. It counts the time in the events kept on the device
  that have been compacted, ended by the last compaction.

## 7.158.0

- The Plan page's Goals pane has a round "+" in its lower right, like
  the Notes page's, that opens the quick New goal sheet the home screen
  widget opens. There's room under the goals to scroll the last one
  clear of it.

## 7.157.0

- Traits keep facts about each person. A trait's editor has a Facts
  section above its parts. Each fact has a name, what its summary of a
  person keeps, and optionally what to log when that changes. A judgment
  can be judged from the trait's facts.
- A person's page shows each fact's summary of them under each trait's
  score. Tapping the trait shows its facts first, with each summary and
  the changes compaction logged to it.
- A person's editor edits their summaries in place of "What matters".
  Thoughtful's "What matters" fact now holds what that field used to.
  Changes made here aren't logged.
- An event's notes show what compaction changed in people's facts. A
  proposal's menu shows the facts it rewrites, each next to the summary
  as it is now.
- "Person notes" is no longer a fact a judgment can be judged from.

## 7.156.3

- An action added from an event's action picker shows in its color --
  on the Events page, and in the event's dialog -- as soon as it's
  saved, rather than only once the actions were refreshed on the Plan
  page. People and locations added or changed there are loaded again
  once they're saved too, so a location shows its group's path.

## 7.156.2

- An action's split chip says "Split the rest", not "The rest", when
  it shares what the others leave.

## 7.156.1

- The Habits pane, and the health of habits and people wherever it
  shows, loads about ten times faster -- most of all in the web app,
  where working it out held everything up until it was done.

## 7.156.0

- The server's memory graph gives "Heap in use (untracked)" and
  "Allocator: free but held" colors of their own, so the heap the server
  uses can be told apart from what the allocator holds and hasn't given
  back.
- How many threads the server ran shows with each memory point, after its
  total ("· 14 threads"), when the server counts them.

## 7.155.0

- A person's "All events" page has a "Load all" button: it asks the
  server for every event that names them -- with them, for them, or with
  a note on them -- over the last 10 years, and shows those instead,
  newest first, each with its date and their note. Tapping one opens it,
  to see. They're asked for when wanted, not kept on the phone.

## 7.154.0

- Goals can be put in your own order: hold a goal on the Goals pane or a
  goal's page and drag it. It moves only among goals of the same
  priority due the same day; dragged past one it can't pass, it says
  why ("It can't go above a higher-priority goal.") and drops at the
  nearest place it can go. The order replaces sorting by title, and
  within a day it comes before the time due, wherever goals are listed.
- Selecting sub-goals on a goal's page, and activating them together, is
  gone: holding a sub-goal now drags it.

## 7.153.0

- The strip saying the metadata spreadsheet or calendar was changed
  outside the server has a close button. Dismissed, it stays away on this
  device until the server finds a later change; the server still lists
  the week's changes, a tap away on the strip when it's back.

## 7.152.0

- On the Plan page, each pane has a hotkey: its title's first letter.
  G goes to Goals, A to Actions, H to Habits, P to People and L to
  Locations; holding Ctrl shows each on its tab. H and L no longer step
  to the pane beside the one shown.

## 7.151.0

- Goals have a priority, P0 the highest, set on a goal's edit page. A
  goal without one inherits its nearest parent's, and with none up its
  tree it's P3.
- Goals are listed by priority, highest first, then soonest due: on the
  Goals pane, a goal's page, the goal pickers, the goals due above the
  Events timeline (after status) and the calendar widget.
- The Goals pane and a goal's page show each goal's priority as a chip,
  as actions have: filled when it's the goal's own, outlined when it's
  inherited or P3 by default.

## 7.150.0

- A goal's page refreshes: pull it down, or tap the refresh button in
  its bar, to load every goal again from the server.

## 7.149.0

- A sub-goal's deadline can follow its parent's: on its edit page, turn on
  "Follow its parent's deadline" and pick the same, 1 day before, 1 week
  before, or any length typed ("2d", "1d 3h"). It moves whenever the
  parent's does. Setting a deadline of its own, or moving it to the top
  level, unties it. Once done, missed or obsolete, it keeps the deadline
  it had.
- The duration picker can count in weeks and days, with a stepper for
  each.
- A goal's status can be changed on its edit page. Saving does what the
  status buttons do: activating its parents, deactivating its sub-goals,
  or asking what becomes of those left open.

## 7.148.0

- An Add goal home screen widget: a one-cell round button with the app's
  goal icon, its bullseye centered on the button, that opens the app
  straight into the New goal sheet, with the keyboard up, as the Add
  note one does for a note.
- The home screen calendar has a goal button next to its "+", opening the
  same sheet. Each is a 48dp tap target round its 32dp circle, so the two
  side by side are easy to hit apart.
- Long-press the app icon for Add goal too, beside Add note; either can
  be pinned to the home screen.
- The emulator check that the home screen "+" brings up the keyboard
  checks the goal button too, from the same four states.
- On a phone, the New goal sheet puts More and Add on a line of their
  own under the date, rather than squeezing the date's -, + and Today
  onto three lines beside them.

## 7.147.0

- Esc does all U does, and more: where nothing else takes it, it goes up
  a level -- from a goal's page back to the Plan page, say -- as U does.
- In a text field, Esc only ever leaves the field, even in an editor: a
  second Esc then closes it (warning first, with changes made).

## 7.146.0

- The goals due on a day, above the Events timeline, go active first,
  then inactive, done, missed and obsolete; within each, those due at a
  time by time, then those due by the day's end, by title -- the Goals
  pane's order. The calendar widget, showing only active ones, has them
  in that order too.

## 7.145.0

- Ctrl+; sets a goal from anywhere, in a sheet like the New note one:
  its title, and the day it's due, today to begin with, shown with its
  day of the week ("Thu, Oct 22"). - and + move the day (not before
  today), Today goes back to today, and tapping the date picks one. It's
  added active, at the top level, due by the end of that day. More goes
  on in the full New goal page, with the title and day as typed.
- What's typed is kept as a draft, on the device, until the goal's added:
  the next sheet carries on with it, and its trash can throws it away.

## 7.144.0

- J and K go down and up a person's or a habit's trait scores, as they
  do other lists; Enter opens the one highlighted, showing how it was
  reached.

## 7.143.0

- An event's action, with its split chip, is level with the plow beside
  it again, as a location is with its pin: the chip is no taller than
  the line. A goal's split chip is the same.
- A split chip is still easy to tap: a lone action's sits at the row's
  end and is tapped anywhere in the row's height, as the map button is;
  with several, each is tapped anywhere in its line's height, and a
  little either side.
- An action given neither a duration nor a percent says "The rest" on
  its split chip, not "Even share".
- A split's Minutes option is Duration, set with the usual duration
  picker: typed as "1h 30m", "90m" or "1:30", or stepped an hour or 5
  minutes at a time.

## 7.142.0

- The home screen calendar shows the active goals due each day at the
  top of that day: the two due soonest, each a line with the goal icon
  and its title (cut off with "..." if it's too long), so together
  they're one event's height, and "+N" for any more.

## 7.141.0

- Ctrl+Enter presses Done in every picker sheet -- actions, goals, who,
  where -- and Save (or Done, or Set) in the commute, cursor time,
  share, priority color and edit-cancel dialogs, as it already did in
  the event, action, person and properties dialogs.
- Enter in a picker's search moves the keyboard to the top result,
  rather than picking it: Enter or Space there picks (or unpicks) it, and
  J goes on down. Before, Enter toggled the top match, so with the
  sheet opened on an event's summary -- which matches its own action --
  it unpicked that action.

## 7.140.0

- The goals due on the day shown are in a strip above its timeline,
  under the all-day events: a pill each, with its time if it's due at
  one, those done, missed or obsolete struck through. Tap one to open
  it; fold the strip to a line with its arrow, and it stays folded.
- The sample data has goals due today.

## 7.139.0

- Diagnostics has a refresh button in its app bar, for desktop and the
  web: it refreshes the pane shown just as pulling it down does, with
  the same indicator.
- The memory graph follows how far apart the server says its samples
  are (`memory_interval_seconds`; a second, from an older server): it
  says "the most of each minute" for the new server's, gives a point's
  time to the second only when samples can be under a minute apart,
  and offers no bucket finer than the samples.

## 7.138.0

- An event's people and places can each take a share of it too, as its
  goals and actions can: minutes, or a percent of what the minutes
  leave, and the rest as well. Tap the chip on someone, or a place, in
  the Who or Location sheet to set it.
- A share that takes the rest as well says so in words ("45m + the
  rest"), and its box is "And the rest too".
- Each person given neither takes all the rest of the event, as goals
  do: an hour with Sam and Kim is an hour with each on the People
  pane. The "By person" summary scales them down together so it still
  adds up to the day.
- Each place given neither shares the rest evenly with the others, as
  actions do, in the "By location" summary.
- A trait's duration with someone counts only their share of each
  event.
- Needs the server that keeps people's and places' shares to set them.

## 7.137.0

- The Diagnostics page's Memory graph shows what the server's memory is
  made of, stacked: each tab of the metadata spreadsheet it keeps, the
  calendar it keeps, and the rest of the server, at the foot. The tabs
  are one "Sheets" layer while there are more than three; its arrows
  open it out into each tab.
- Tapping a layer in the graph's legend shows it alone, summed up under
  the graph on its own; tapping it again, or All, shows them all.
- Tapping the graph, or hovering on it, says under it what that point is
  made of, largest first. At first it says the latest.
- The server samples its memory up to once a second, after each call
  and each refresh in the background, so the graph is joined, not dots;
  it breaks where samples are more than 15 minutes apart.
- An older server's memory, not broken down, is one layer, as before.

## 7.136.0

- The Diagnostics page has hotkeys: H and L go between its Server and
  App panes, J and K from graph to graph (outlined while highlighted;
  Home and End to the first and last), and = and - zoom the pane's
  graphs in and out.

## 7.135.0

- An event's actions can each take a share of it, as its goals can:
  minutes, or a percent of what the minutes leave. Tap the chip by an
  action in the event's Actions row to set it. An action with neither
  shares what's left evenly with the others given neither, so events
  whose actions have no shares count as they always have.
- A goal or action given minutes or a percent can take the rest too
  ("+r"): the box under the minutes or percent.
- A goal with neither now counts the rest of the event (what the other
  goals' minutes and percents leave), not the whole of it.
- The day's summary and the Plan page's time by action count each
  action's share, and so does a trait's duration of an action, by the
  same reckoning.
- An event isn't shortened below what its actions' minutes take, as it
  isn't below its goals'.
- Needs the server that keeps action shares to set them.

## 7.134.0

- On a goal's page, J and K go from sub-goal to sub-goal, not to the
  buttons over them or the history under them.
- J and K now work only where there are items to go through: the Plan
  page's panes, a goal's sub-goals, a menu, and the lists of the People,
  Travel times and Notes pages, of a page of events, and of a picker.
  Elsewhere -- in a dialog, say -- they do nothing, and Tab and
  Shift+Tab go from button to button.
- E edits what's being read, as its pencil does: on a goal's, habit's,
  person's or trait's page, as it already did a description.
- Home and End highlight the first and last item, wherever J and K go
  through items -- scrolling a long list to its start or end -- and on
  the Events page, the day's first and last event.
- In an event's dialog, J and K no longer go between its parts: Tab and
  Shift+Tab do.
- U goes up a level, as the back button does: from an editor to what
  it edits (with changes made, as Esc does), from a page -- a habit's,
  say -- to the one under it, and out of a dialog or menu. A field's
  letter is never U.
- Enter and Space press nothing in a pane of the Plan page swiped away
  from: what was highlighted there is let go.

## 7.133.0

- A strip across the top of every screen says when the metadata
  spreadsheet or the calendar was changed outside the server in the last
  week -- how many times, and when last -- and goes once the server says
  there were none. Tapping it lists each change, newest first: when, what
  (cells edited, a tab deleted, events changed), which tab, the cells as
  found and as the server put them back. The spreadsheet is the
  server's alone, so hand edits are put back. Needs the server that warns
  of them.

## 7.132.0

- + makes a new one of what's shown, as the page's or pane's + does: on
  the Plan page's Goals pane a goal, and on a goal's page a sub-goal; on
  its other panes an action or group, habit, person or location; on the
  People and Travel times pages, a person or circle, or a travel time.
  On the Events page, + does what C does, and on the Notes page what
  Ctrl+M does. Where two keys do the same, the list of hotkeys (?) and
  the hint while Ctrl is held give both: C / +, Ctrl+M / +.

## 7.131.1

- An event added in the app and changed or cancelled from a dialog
  opened while it was still saving is changed as saved. That change used
  to be refused for good, offering only Retry, which failed again, or
  Drop. A change still waiting from before, made this way, now says to
  drop it and make it again, without retrying it.

## 7.131.0

- S presses the Sign in button, where a page asks you to sign in.
- J and K go from item to item -- on the Plan page, from goal to goal,
  not through each goal's edit button, nor the buttons over the list
  (nor, on the Actions pane, the Priority colors link);
  in a dialog or menu, from row to row. Tab still goes to every button.
  With nothing highlighted, J starts at the first item in view (on the
  Goals pane, the first goal) and K at the last. With the item
  highlighted scrolled away, they go on from it, scrolling the next
  one into view.

## 7.130.0

- A goal can be marked missed: not reached, and no longer pursued.
  It's closed like a done one -- listed only when the filter shows
  missed goals, and reopenable -- and a goal's page offers it beside
  Mark done (and in its menu); what's still open under a goal can be
  missed with it. A required sub-goal that was missed doesn't hold up
  its parent being done. Needs the server that has missed goals.

## 7.129.0

- An event's goals can be added, changed and cleared while reviewing
  what a compaction says happened, in its dialog's Goals row, as on the
  calendar -- for a new event too. Before, a goals edit was refused until
  the proposal was confirmed. Needs the server that takes goals on
  amend_proposal's creates.

## 7.128.0

- When several of the things one change touches were changed elsewhere
  -- goals saved together, or events moved to make room -- each is
  shown in turn to resolve, field by field, and the change is saved once
  they all are. Before, only the first was found.
- "Keep mine" on a change made elsewhere saves yours over it, as before,
  now saying the version it's made over -- which the server now asks of
  every change.
- A change kept from an older version of the app, which didn't say which
  version it was made to, says the one last read when it's sent.
- Events made by a change that moves others to make room have ids of
  their own, so if the calendar stops that change partway, sending it
  again doesn't make them twice.

## 7.127.0

- Events can be tagged with goals: the event dialog has a Goals row,
  picked from the goals the way actions are, each picked goal's chip
  tapped to set how much of the event it takes -- all of it, some
  minutes, or a percentage of what the minutes leave. Tagging an event
  with an inactive goal offers to activate it from when the event starts.
- On the Events page, an event's goals are listed under its actions
  where there's room, and a goal icon -- two stacked, for more than one
  goal -- replaces its priority chip.
- The app won't shorten an event -- from its dialog, by moving it, or
  making room for another -- below the minutes its goals take: it says
  so, and the goals' shares can be changed first.

## 7.126.0

- Goals: a new pane on the Plan page, "Goals" (aim), first of the five,
  for outcomes you mean to reach and can mark done. It lists your top-level goals,
  soonest due first, each with its deadline and the time spent toward it
  against what you expect it to take; the summary splits the window's
  time by top-level goal. The tabs are narrower, so all five fit on a
  phone.
- A goal's page shows its path and how deep it is, its status, deadline,
  history, description and definition of done, and the goals under it,
  each opening a page of its own. Mark a goal done or obsolete and you
  pick what becomes of what's left open under it: done, obsolete, or
  moved, under another goal or a new one. Activating a goal activates the
  goals it's under; select several inactive sub-goals to activate them
  together, giving each a deadline (end of today, end of this week, a
  date, or its parent's). Moving a goal offers to make it fit its new
  parent, and deleting one warns if events are tagged with it.
- Descriptions and definitions of done are HTML, edited in a large box
  with a preview a swipe to the right.
- Goals are saved through the write queue like everything else, offline
  too, and checked against the server's rules before they're queued. A
  change to several goals at once -- closing a goal and what's left open
  under it, say -- is saved as one change, checked whole; if another
  device changed one of those goals meanwhile, only that goal's part
  waits for you to resolve it.

## 7.125.1

- Carrying over what an older version left waiting is safer still: with
  an older version's window still open on the web, a note it adds while
  the new one carries the rest over is kept, to be carried over next;
  and anything left waiting that can't be read stays where it was rather
  than being lost.

## 7.125.0

- A change to an event is made to the event as you saw it. One changed
  elsewhere since -- on the calendar, say -- is made to it as it is now
  when the two touch different fields; when they touch the same, it
  waits for you to pick, field by field, from the changes waiting. So
  is each event a change moves or cancels to make room for another: one
  changed elsewhere is resolved on its own, or dropped from the change
  while the rest is saved.
- A new event has its own id from the moment it's made, so it's made
  once however often it's sent.
- Every write is made once by what it names and the version it was made
  to, rather than by an id kept for each write.

## 7.124.0

- Notes save through the same queue as everything else: a new note has
  its own id from the moment it's written, so it's saved once however
  often it's sent, and keeps its id when its time changes. An edit is
  made to the note as you last saw it; one changed elsewhere since waits
  for you to resolve, from the bar at the foot of the page.
- Notes waiting to save from before the update carry over, so nothing
  waiting is lost.
- Cancelling a change the background task is sending at that moment is
  refused, as it should be, rather than said to be done.

## 7.123.0

- Actions, action groups and the priority colors save the way people
  and places do: each change is kept on the device and sent once, in
  order, and shows at once on every page. One changed elsewhere since is
  merged when it's to other fields, or waits for you to resolve, field by
  field, from the bar at the foot of the page.
- Action saves waiting from before the update carry over, so nothing
  waiting is lost.

## 7.122.0

- A refresh button beside the menu, on the Day, Plan and Notes pages,
  refreshes the page -- on Plan, the pane shown -- as pulling it down
  does, for refreshing with a mouse. It spins until it's done.

## 7.121.0

- The arrow keys scroll the Plan page's pane shown -- Locations, say --
  rather than the Actions pane kept beside it.
- "/" goes to the search box shown, what's in it selected, everywhere
  there's one: each Plan pane, the people list, travel times, and the
  pickers -- the search of the tab shown, in one with tabs.
- Dialogs, sheets and editors have a letter for each field, shown on it
  while Ctrl is held: a text field is focused, what's in it selected; a
  switch or checkbox flipped; a picker opened; a choice -- a status, a
  priority -- moved on to the next. Lists of like things -- parts,
  events to cancel, notes on each person -- go by number. In an event,
  P, C, T, R and N join W, L, D, A and S: its priority, commute, time,
  recurrence and notes. In these, Esc in a text field first leaves it,
  so the letters work; a second Esc closes, as before.
- Holding Ctrl no longer takes the cursor out of the text field it's in.

## 7.120.0

- With the app open in two windows on the web -- a browser tab and the
  installed app, say -- they take turns changing what's waiting to save,
  through the browser's own lock, so neither can write over a change the
  other just made. Before, a note added in one at the moment the other
  saved could be lost.

## 7.119.0

- Notes, actions and changes to events are made once each, too, however
  many times they're tried: each is sent with a write id the server
  keeps, so one sent again after its answer was lost -- a connection
  dropped as it was saved -- isn't made twice.
- A change joins a write still waiting only if that write hasn't been
  tried yet; otherwise it's a write of its own, after it, so a write that
  was made unheard can't hide it.

## 7.118.0

- Circles, location groups, travel times, habits, traits and the scoring
  defaults are saved through the same queue as people and locations:
  each change is kept on the device and sent once, so their dialogs
  close at once, offline too, and what you made shows straight away.
  Changed elsewhere meanwhile, they're merged or resolved the same way.

## 7.117.0

- A change waiting as "Changed elsewhere" is resolved from the list of
  changes waiting to save: Resolve shows each field both you and someone
  else changed, with their value and yours, to pick one or type another;
  the rest of your change is kept, and it's sent again on top of theirs.
  Deleted elsewhere, it can be put back with your changes, or they can be
  dropped; and deleting something changed elsewhere shows what changed,
  to delete it anyway or keep it.

## 7.116.0

- People and locations are saved through a queue kept on the device, as
  notes are: adding or changing one never waits on the server, so it
  works offline -- the dialog closes as soon as it's queued, and the
  person or location shows at once, with its id, ready to pick. Each
  change is sent once, however many times it's tried, and retried until
  it's saved; nothing waiting is dropped unless you drop it. A change
  naming something not saved yet -- an event at a location made offline
  -- waits for it.
- A change made to something changed elsewhere since -- by Claude, say --
  is merged with what changed there when they're to different fields.
  When they're to the same field, or it was deleted, it waits, marked
  "Changed elsewhere", for you to keep yours or drop it.

## 7.115.0

- On the Events page, T goes to now, as the button with the crosshair
  does.
- Wherever J and K don't already do something, they highlight the next
  and the previous thing to tap in what's on top -- the items of the ⋮
  menu, say, or a dialog's buttons -- and Enter taps it.

## 7.114.0

- Ctrl+Enter and Esc work the same in everything with text to save or
  throw away: an event, its description, a note for Claude, the notes on
  what happened, an action, a person or a location, an event's
  properties, and a habit's or trait's page. Ctrl+Enter saves and closes;
  Esc closes at once if nothing changed, but with changes made the first
  Esc shakes the screen and says "Press Esc again to discard your
  changes", and only a second, soon after, discards them. In a text field,
  Esc counts at once -- except in an event, where the first leaves the
  summary's field, for its letter keys.
- A description being read: E edits it.
- In an event, Delete does what its trash can does.
- Ctrl+B, then S, opens the ⋮ menu.
- The up and down arrow keys scroll whatever's on top -- a page, a dialog
  (the list of hotkeys, say) or a sheet -- not only the Events timeline.
- On the Plan page, J and K go down and up the pane shown, highlighting
  what can be opened, and Enter opens it; H and L go to the pane on the
  left or right.

## 7.113.0

- Hotkeys in an event. J and K go between its parts, and Enter opens the
  one highlighted. W opens who it was with, L where it was, D its
  description and A its actions; S opens its summary with the text
  selected, to type over. Ctrl+Enter saves. Esc closes it, but with
  changes made the first Esc shakes it, saying so, and only the second
  discards them. In a list to pick from, / goes to its search.

## 7.112.0

- An event to push that the new or moved event covers part of is split at
  the box's edge: the part outside the box, on the side it isn't pushed
  to, stays where it is, and the rest is pushed whole. Pushing down an
  event the cursor was dropped in the middle of now saves it split, as it
  showed, instead of pushing all of it.
- The part split off is the same event as the one it came from, but for
  its id and times: its judgments, and whether its actions come from its
  label, are copied too.

## 7.111.0

- Hotkeys on the Events page. J and K highlight the next event and the
  one before, starting from the one happening now and going on to the
  next day or the one before past the day's last or first; Enter opens
  the one highlighted, and Esc lets it go. H and L go a day back and on.
  The up and down arrow keys scroll the timeline, by an hour, or as much
  as Settings' new Keyboard section says. C makes an event, its cursor at
  the end of the event highlighted, or at now: J and K move the cursor,
  Enter sets the start, J and K then move the end, and Enter goes on, as
  ✓ does. Esc leaves it, as ✕ does.

## 7.110.0

- Hotkeys, on the web or with a keyboard plugged in. Ctrl+M writes a
  note over whatever's open, and closing it goes back there. Ctrl+B, then
  N, E or P -- Ctrl let go first -- goes to Notes, to Events at now, or to
  Plan; while a dialog is open the screen shakes instead, so it's saved or
  discarded first. Ctrl+Enter saves the note being written. Esc leaves a
  text field. Hold Ctrl to see the hotkeys on the buttons they stand for,
  and press ? -- or pick Hotkeys from the menu -- for the list of them.

## 7.109.1

- A location a compaction makes -- as it's applied, or as you or Claude
  settle what it adds -- is named on its events at once, not shown by its
  id until the Events page is opened again. People and actions it makes
  are named at once too.

## 7.109.0

- A note under a proposal's bar shows all of its text, not just its first
  two lines. The panels above the timeline scroll once they fill half the
  page, so a long note can't push the timeline out of view.

## 7.108.0

- A habit's page shows what it's built on -- the habits and people under
  it on the habit graph -- below what it's for, as its editor does. Until
  now that was only seen while editing it.

## 7.107.0

- A description, where it's read in full -- its sheet, and a Google
  Calendar event's -- can have its text selected by touching and holding
  it, to copy.

## 7.106.0

- An event too short or too narrow to list its locations down its right
  shows them on its summary's line instead, before its diamonds. Its
  summary keeps at least half the line; a location cut short ends in an
  ellipsis, and the event's priority chip makes way for it.

## 7.105.0

- A new event starts at the place of the event before it. If that was a
  commute, or had no place, it starts at the place of the event after
  that one instead, unless that's a commute too. Logged from Google
  Calendar with a location of its own, it keeps that instead.

## 7.104.2

- Scrolled to the foot of the timeline, an event drawn on past midnight
  is clear of the buttons there: the room below the timeline grows by
  as far as it's drawn past.

## 7.104.1

- An event drawn past midnight at the foot of the timeline, pushed down
  by those above it, can be tapped to open it, as far as it's drawn.
  Without one, taps below midnight do what they did.

## 7.104.0

- Moving an event, the commute button shows at each end unless the event
  next to it is at the same place; an event with no place counts as an
  unknown one. It opens "Edit commute from … to …", listing every way to
  commute, each with the time the travel times give it and which travel
  time that is.
- Picking a way opens its summary and how long it takes, with where it
  goes and the expected time above. It edits the commute already there,
  past events at the same place, keeping its other actions and its own
  summary, and pushes it with the move; or it makes a new one against
  the event. "No commute" takes the commute there away.
- "A way to commute" in an action's dialog now says events with a
  commute are pushed with the events they lead to or from.

## 7.103.1

- On a small phone, the panels over the day's timeline -- its summary,
  weather, all-day events and Claude's proposal -- take at most half the
  page, scrolling within it past that, so the timeline always has room,
  and an event shown from the home-screen widget is in view.

## 7.103.0

- An event's description opens to read first, laid out as Google
  Calendar writes it, its links tappable; the pencil at the foot of the
  sheet edits it. A blank one is edited at once.
- The event dialog's description row shows it the same way, in smaller
  text, cut off with a fade when it's long.

## 7.102.1

- Swiping quickly across the Plan screen's panes no longer drops you
  back on Habits. Its list scrolling to where it opens was swiping the
  panes back to it too.

## 7.102.0

- The Travel times page has a search, which has the keyboard as soon as
  the page opens: it narrows the list by the places a travel time is
  between, its ways of getting there, and its note.

## 7.101.2

- In the actions list, an action that's a way to commute has a walking
  person for its icon instead of the plow.

## 7.101.1

- In the travel time editor, the action a way is by is marked with the
  commute icon, the walking person, instead of the directions sign.

## 7.101.0

- The timeline snaps to 5 minutes by default, instead of 15. A grid
  already picked in Settings is kept.

## 7.100.3

- The weather strip's line for a day gives its chance of rain whenever
  there's any, not only from 10%.

## 7.100.2

- Making an event repeat, changing how it repeats, or stopping it now
  shows the series' later events on the days after at once. Before,
  days already loaded kept showing what they had until they were
  reloaded by hand.

## 7.100.1

- Commutes are shown with a walking person instead of the bus and car,
  wherever their icon appears.

## 7.100.0

- Every picker of actions, people, habits and locations is now the same
  sheet, up from the foot of the screen, with the keyboard up to search
  at once -- what's typed already, if anything, selected to type over.
  Picking one action (an action's group, a habit's action, a keep rule's
  action) and picking what a habit or person is built on were dialogs;
  they're sheets now, as an event's actions are.
- Each picker starts with every group open, so what's in them is to
  hand: the action groups when picking how a travel time goes ("By"),
  say. Each group's arrow still closes it.
- Editing an event's actions in its Details opens the sheet at once.

## 7.99.0

- Notes being written are kept as drafts. What's typed in the note sheet
  is kept on the device as it's typed, so swiping the sheet away,
  switching pages or closing the app loses nothing. Drafts show on the
  Notes page at their time, dashed and in italics, and aren't sent until
  they're added; tap one to carry on with it, or use the sheet's trash
  can to throw it away. An edit you haven't saved is kept as a draft
  change, in its note's place.
- Edits and deletions of notes are queued on the device before the sheet
  closes, as new notes are, and retried until the server has them. They
  show on their notes until they're saved (a deletion struck through),
  and one the server refuses, for a note already compacted, waits to be
  cancelled. Undo on a deletion takes it back while it waits.

## 7.98.0

- An event's map location can be given to a location, from the Map
  location page of its location sheet: "Assign to a location" opens a
  picker over the sheet. Tapping a location with no map location gives it
  this one at once; one with another opens its dialog, the new one in its
  map location, the old under it, to save or not. Or a new location is
  made, named as it's typed, with this map location. Either way the event
  is at that location after, with no map location of its own.

## 7.97.1

- A note added from the New note sheet can't be dropped any more. The
  sheet keeps the note on the device itself before it closes, rather
  than leaving that to the Notes page, which lost it if it was gone by
  then: switched to Events by a tap on the home screen calendar, say.
  If the note can't be kept, the sheet stays open with it, saying so, to
  try again; and a note that wasn't kept no longer shows as waiting.

## 7.97.0

- The home screen calendar's title ("Calendar", and its "+") can be at
  its bottom instead of its top: long-press the widget and open its
  settings (on Android 12 and later; before, as it's added). Each widget
  keeps its own.

## 7.96.0

- In an event's details, a location with a map button sits level with
  its pin, its row no taller than the others. The button has the row's
  full height to be tapped in.

## 7.95.0

- The Events page's weather bar shows the temperature, in the units
  chosen. Where the forecast is by the hour, a label goes every third
  hour from a quarter hour after the forecast was fetched, so the first
  is soon after now. They hold still till it's fetched again, staying as
  now passes them, as today's sunrise does; then they fade out, and back
  in where they now go. Further out, there's one label in each part of
  the day. Where the chance of rain is labeled at the same time, the
  temperature is just below it.

## 7.94.0

- The weather's place given by latitude and longitude is easier to set
  and check: "Paste coordinates" fills both from what a maps app copied
  ("47.6062, -122.3321", or "47.6062° N, 122.3321° W"), and pasting that
  into either field splits it across both. Once both are a place, "Open
  in maps" shows it in a maps app.

## 7.93.1

- The Background updates page has the weather first, then everything
  else under a "Time Tracker" heading.

## 7.93.0

- The home screen calendar gives each day's weather in its header, while
  the weather's on: the chance of rain whenever there's any, the high
  and low, and the sky's icon -- today's chance, high and low being
  what's left of it. It's redrawn with each forecast, the background's every 15
  minutes among them. Too narrow for all of it, the days are named
  shorter, then the high and low are left out.

## 7.92.0

- The Events page's weather bar marks sunrise and sunset, from the
  forecast: an orange badge across the bar, the sun on the horizon, with
  its time beside it in orange after an arrow up or down. Today's are
  marked even once they're past; days past and beyond the forecast have
  none.

## 7.91.0

- An event's dialog has a Commute chip next to its priority: filled when
  the event is part of a commute, outlined and faded when it isn't.
  Tapping it opens a switch, "This event is part of a commute".

## 7.90.0

- Turned on, the weather's for a place given by its latitude and
  longitude, to start: turning it on no longer asks where the device
  is. Its location is asked for only if "Where this device is" is
  picked, now under the place in Settings. Weather already on for where
  the device is stays so.

## 7.89.0

- The weather's fetched in the background every 15 minutes, to start:
  a new choice on the Background updates page, and Android's shortest.

## 7.88.0

- The weather, from Open-Meteo, where the device is or for a latitude
  and longitude given. Turned on in Settings -- the location's asked
  for only if it's for where the device is -- a strip over the
  Events page's timeline gives the day's sky, high and low and chance
  of rain; today, whether rain's coming in the next three hours; and
  the week's days, to go to. The band beside the timeline shows the
  weather from now on in place of the priorities: the sky's color, and
  a blue bar as wide as rain's likely, labeled with the chance. It's as
  precise as a forecast can be: by the quarter hour, then the hour, then
  parts of days, then whole days. Units (°F or °C, inches or
  millimeters) are in Settings.
- The forecast is kept on the device, shown at once as the app opens,
  and fetched in the background on Android -- every hour, or as the
  Background updates page sets -- for where the device was last found
  while the app was open: never asking for its location there.

## 7.87.0

- An action can be a way to commute -- getting from one place to
  another, such as Drive or Walk -- switched on in its dialog. A travel
  time's "By" offers only those, and the groups they're in, plus whatever
  it was already by. Needs a server that keeps an action's commute.

## 7.86.0

- A location's or location group's travel times, in its edit dialog from
  the Locations pane: each one to or from it, tapped to edit, and "Add
  travel time", which picks the other place and opens the travel time
  both ways between them (the one there is, or a new one).
- The travel time editor has a button between From and To that switches
  them round.

## 7.85.0

- A person's page and a habit's share their health, Traits, Events and
  Cancelled sections, their headings and their pencil, so the two stay
  alike. Nothing on either page looks or reads differently.

## 7.84.0

- Tapping an action or group in the Actions pane, or "Edit" in its menu,
  opens it ready to edit, as a location does: its name, the group it's
  in, its status (an action's), priority, color and note, each said
  where it's inherited from. "Details", and tapping a value before
  editing it, are gone. Adding an action or group uses the same dialog.

## 7.83.0

- Editing a person or a habit, how their traits combine is above the
  traits, not below them, and edited with a sigma in place of the tuner
  -- as is every "how they combine". Their page says in brief how the
  traits combine: their own way, or the defaults'.
- A habit's page shows its events and its cancelled events in brief, as
  a person's does -- how many, their time, the most recent and the
  oldest -- with "All events" and "All cancelled events" opening the
  lot. Pulling it down loads the events again, as on a person's page.

## 7.82.0

- On the Events page, a commute has a small icon before its summary.
- Where there's room, each event lists down its right the locations it
  was at, the people with the user, and those it was for, each after its
  own icon -- a dotted outline for those it was for -- side by side
  while they fit: as many lines as the card has room for, and none on a
  card too narrow for them.

## 7.81.0

- Commutes. Moving an event that has a location, a commute button shows
  outside the "−" and "+" at an end of the box, when the nearest event
  that way is at another place. It offers the ways the travel times have
  of getting between them (actions, by their own time or their group's),
  each with how long it takes: a range taken at its middle, rounded up to
  five minutes. With none yet, or to add another, "Add a travel time…"
  opens one from there to there, then offers it. The one picked is made with the
  move, against the box's edge, and rides with it as the box changes,
  trimming what it runs into; tapped again, the button takes it away.
- A commute is marked as one on the event (its facts' commute), not
  known by its action, so a walk for its own sake is never taken for
  one. A commute right before or after an event that's moved starts out
  pushed up or down with it.

## 7.80.0

- The Plan page's Actions pane is laid out as the Locations pane is:
  each action and group indented under its group, after a plow or a
  folder in its color -- filled where the color is set on it, outlined
  where it's inherited -- in place of the colored bands. Groups are
  always open, and tapping one edits it, as tapping an action does.
- Its summary's first page is "By action", not "Visible actions".

## 7.79.0

- One picker everywhere: a location or group's "Inside", and a travel
  time's "From", "To" and "By", open the sheet the Events page picks
  actions, people and locations in -- searched (with "Any"), and browsed
  as a tree of folders -- where tapping one picks it. A group is picked
  with a tap too; its arrow opens it.
- An event's Location page shows the location groups as folders, as its
  Actions page does the action groups.

## 7.78.2

- An event's location is read only as a list (`location_ids`), as the
  server now sends it; the single `location_id` from before is gone.

## 7.78.1

- Habits pane: a person's trend sparkline is now in red, yellow and green,
  as a habit's is. The People pane and a person's page keep their gray to
  green.

## 7.78.0

- Travel times: roughly how long it takes to get between two places --
  locations, or location groups such as a neighborhood -- by each way of
  getting there, such as Drive or Transit (any action or action group).
  The Locations pane's commute button lists them. Each way's time is set
  in hours and minutes as other durations are, with an "Up to" for one
  that varies. A travel time counts both ways unless it's set to one way,
  so the way back can have its own.

## 7.77.0

- Locations can be grouped: by neighborhood, by city, and so on. The
  Locations pane's folder button adds a group, which can sit inside
  another. A location's editor picks the group it's in. The pane shows
  each group with what's in it indented under it; tapping one edits or
  deletes it, and deleting one moves what was in it up a level.
- Searching the locations, and picking an event's location, shows the
  groups each one is in beside its hint.

## 7.76.0

- An event can be at several locations, when it moved between them: the
  Location page picks as many as it was at, as With and For pick people,
  and the event shows each ("Home, The park"). Time by location counts
  each, and an event with no map location of its own opens the first of
  its locations' that has one.

## 7.75.0

- Picking an event's actions, people and location is quicker:
  - The search starts with the event's summary, selected, with the
    keyboard up, so you can type over it or pick from what it finds.
  - An "Any" toggle beside each search shows what matches any word typed,
    the best matches first, rather than only what matches every word.
  - Tapping anywhere on an action group opens or closes it.
  - "Add action", "Add person" and "Add location" open the usual editor,
    named as you searched, and pick what's added.
  - Long-pressing an action, group, person or location edits it.
  - Swiping between With and For, or to Map location, puts the keyboard
    in that page's box, its text selected; each keeps what you typed.

## 7.74.0

- A location can have a map location: an address, a place's name or a
  link, set where it's added or edited. An event there with no map
  location of its own still gets the map (or arrow) button, which opens
  its location's; one with its own opens that, as before. On the event's
  Map location page, the location's shows as a hint.

## 7.73.1

- "Scoring defaults" is in Settings now, saying what each default is,
  rather than under the traits.
- A scoring page starts from what's in effect without its own: a habit
  layer's from the lowest score -- the 0th percentile -- and a person's,
  habit's or circle's from the defaults', rather than from the mean. Saved
  as it starts, it goes on following the default.

## 7.73.0

- How scores combine is edited in the app. A judgment part's card says
  how to aggregate its judgments: by event or by time, the mean
  or a percentile, and only the best, worst or most recent few events --
  or, by time, hours, entered as a duration.
- A trait's page edits how its parts combine, each part's weight among
  it; a person's or habit's traits, how their traits combine and, trait
  by trait, how its parts do for them; a circle, how its people do. Each
  says what's used without one, and "Reset to default" goes back to
  it.
- "Scoring defaults", under the traits, sets them for everyone: a
  person's or habit's traits, a circle's people, and a habit layer.
- The sample data weighs Thoughtful's judgment twice, and scores
  Present's judgments by their events' time.

## 7.72.0

- A proposal that no longer plans against the calendar -- because
  something it decided about was changed or deleted since -- goes on
  showing its events as it last planned, rather than the calendar under
  it, with a line under its bar saying so. Why it no longer plans is
  still said at the foot of the page. The app keeps them from run to run.
- A proposal's menu can hide it, to show the calendar under it ("Hide
  proposal"), and show it again. Hidden while it no longer plans, the
  calendar can be changed directly, to fix what it no longer fits: once
  it plans again, it's shown again by itself. Hidden while it plans, the
  calendar is there to look at, but not to change.
- A proposal whose apply stopped partway no longer says at the foot of
  the page that it no longer fits the calendar: its bar says to retry.
  It's shown as it's being applied, and hidden, the calendar under it
  can be looked at but not changed, so nothing changes under the apply.

## 7.71.0

- Scores combine as the server's new scoring settings say. A judgment
  part can weigh each judgment by its event's time and take a
  percentile, or only the best, worst or most recent few events or
  hours; a trait, a person's or habit's traits, and a circle can each
  set how theirs combine -- weights, a percentile, only the best or
  worst few, a cap while any is low, a score for what isn't rated --
  with the scoring defaults for the rest. Without any, nothing changes:
  the mean, and a habit layer's lowest.
- A part's weight is its trait's now, kept by the part's id, so the
  Weight field has left the parts editor; a trait's page still shows
  each part's weight, and how its parts combine.
- Editing parts keeps each one's id, so its judgments stay with it, and
  a judgment's lookback and scoring, which the editor doesn't show.
- The defaults are loaded with the traits; a server from before them
  has none.

## 7.70.1

- Once a proposal is confirmed and applied -- here, or by the background
  task -- each of its days goes on showing what it said happened until
  that day has been loaded again, rather than flashing back to the
  calendar as it was before the apply.

## 7.70.0

- A number-of-events or time-spent part says what happens when you're
  short of its target: "Partial credit" (35h of 40h scores 88) or "Fade
  when missed" -- no partial credit, falling from 100 to 0 over the days
  you give it after the target was last met. That replaces the bare
  "Zero at, in days" field, and a part's one-line description says
  when it fades.
- Every part in the parts editor -- for a habit, a person or a trait --
  ends with its score as it stands: "Yesterday: 0 · 35h of 40h in the
  last 7 days; not met in the last 14 days", and, for one that fades,
  what partial credit would score. A trait's parts are scored for you.

## 7.69.2

- While an event is being moved, the red "overlap" tint where it was
  goes away: the faded event left behind no longer counts as
  overlapping anything. It comes back if the move is called off.

## 7.69.1

- Why a compaction proposal can't be confirmed any more is said in the
  status bar at the foot of the page, as other errors are -- tap it for
  the whole message -- instead of under the proposal's bar, where a long
  one pushed the calendar out of view.

## 7.69.0

- The web app can be built with a relative `MCP_URL`, such as `/mcp`,
  for a server on its own origin: it's resolved against the page's
  address. The Android and Windows apps refuse one at startup, saying
  why.
- The web build's Content-Security-Policy tool takes a relative
  `MCP_URL` too, and a server without sign-in, which has no
  protected-resource metadata.

## 7.68.0

- The app connects to the server before it signs in, and asks you to sign
  in only when the server wants it. A server built without sign-in
  (`AUTH_DISABLED`) is used as it is, with the amber strip, About and
  Settings saying so, and no Sign out.
- So there's no longer a build of the app without sign-in:
  `DISABLE_AUTH` is gone, and the same build works with either server.

## 7.67.1

- The app knows a server skips sign-in by the flag in its handshake
  (`_meta`'s `time-tracking/authDisabled`), not by its wording, which may
  change.

## 7.67.0

- A build without sign-in, for a corporate network whose proxy signs
  people in (`--dart-define=DISABLE_AUTH=true`): it never signs in and
  sends the server no token. An amber strip across the top of every
  screen says so, as do its title and About ("Time Tracker (no
  sign-in)") and Settings; a server that still wants a token is
  explained rather than asked to sign in to.
- The app shows the same strip when the server it connects to says it
  skips sign-in.

## 7.66.1

- Tapping an event on the home screen calendar with the app closed opens
  Events on the event's day, as it does with the app open, rather than
  on today. The event's near the top, where it stays in view as the page
  finishes loading.

## 7.66.0

- The Habits pane is a graph: each habit can be built on others, and on
  people. Layer 0, at the bottom, has what's built on nothing; each
  layer above, what's built on those below. Each habit is a chip in its
  action's color, with its trend, its consistency and its star; each
  layer has a trend of its lowest ratings. Hold a chip to pick what it's
  built on, or archive it; a habit's editor picks them too.
- People can be on the graph: the person button puts them there, built
  on habits and other people, and holding one takes them off.
- By default it shows only what's unlocked -- what has every foundation
  on track, or not rated yet -- saying how many more wait; the lock
  shows them all. The search marks what matches and shows what it's
  built on. It opens at the highest layer on track with everything
  below it.
- Consistency: how many days in a row a habit has been on track, or a
  relationship healthy, under its rating -- "1d", "7d", up to ">30d".
- A new kind of trait part, spacing: never too long between events of
  an action -- meals, say -- with exceptions, like sleep, that stop the
  clock and can set the time left after them.

## 7.65.0

- An event that doesn't repeat says "No recurrence" in its summary, and a
  new event does too. Tapped, it opens the same editor a series has,
  starting weekly on the event's day, to make it the first event of a
  series; "Don't repeat" takes that back before it's saved.

## 7.64.0

- An event's map location that's just a web link -- to a map, or a
  video call -- has an arrow by it instead of the map button, and opens
  the link itself rather than searching for it in a maps app.
- A Google Calendar event's sheet has the same button by its location,
  when it has one.

## 7.63.0

- Google Calendar events on the Events page (Android): turned on in
  Settings, which asks for the calendar permission, they're read from
  the phone -- never sent to the server -- from the Google calendars
  picked there, by account, each account's own to start with. Refused,
  only this is off, and Settings says so, offering the app's Android
  settings if it's refused for good.
- On the timeline they're drawn faintly behind your own events, a strip
  at its right edge marking each; a button beside "now" brings them over
  your events instead. All-day events are pills in a strip over the
  timeline, folded to a line if you like.
- Tapped, one shows its time, location, calendar and description (its
  HTML drawn, links tappable), with **Open in Calendar**, and **Log
  this**, which starts a new event at its times with its title,
  description and location.
- An event's location sheet has a second page, **Map location**: where
  it was, as a maps app would find it. With one, a map button by the
  event's location opens it in your default maps app.
- The location list picks with radio buttons: only one can be picked.
- An event being moved, drawn faintly where it was, no longer shows
  what's behind it.

## 7.62.0

- The pending event box, and its "+" buttons, are moved by pressing and
  holding them for a moment, then dragging -- with a buzz, and the box
  lifted while it's held. A quick swipe over them scrolls the timeline
  instead of moving them. Tapping a "+" still stretches the box a step;
  the handles at the right of its lines still drag at once.

## 7.61.0

- Diagnostics: the median, p95 and max lines across the tool calls'
  graphs say whose call each falls on -- "Max · confirm_proposal ·
  5.0 s" -- even with all the tools shown. A median halfway between
  two calls names both their tools; a value several tools' calls share,
  as timeouts do, names them all, the commonest first -- as many as
  fit across, and how many more. The mean, which is no one call's,
  still says which tools are shown.
- Lines that fall together, as p95 and max often do, are labelled once
  ("p95, Max · ..."), and the median's label sits under its line, clear
  of the mean's.

## 7.60.1

- Tapping the home screen calendar's "Today" or its title while the
  app is open no longer leaves it a blank grey screen.
- Tests for the home screen calendar: on an Android emulator, that it
  shows the events and that tapping an event, a day or its "+" opens
  the app where it should; and that each tap shows the right day, and
  event, on the Events page. Builds for that test (with
  `--dart-define=CALENDAR_PIN=true`) offer to add the calendar to the
  home screen from the app's menu; others don't.

## 7.60.0

- Diagnostics: the tool calls' and the server's memory graphs draw each
  sample as a dot, no longer joined by lines -- they come in bursts with
  long gaps between, which the lines drew across. Dashed lines mark the
  mean, median, p95 and max across each, labelled with which it is, the
  tools shown, and its value.

## 7.59.0

- When Notes, Events or Plan can't load, it tries again by itself --
  after 5s, 10s, 20s, 40s, then every minute -- until it loads.
- With what was loaded before still shown, it no longer says so over
  the page: the line at the foot of the screen does ("Couldn't load
  events: trying again at 9:42 AM"), and tapping it says why, to try
  again now. With nothing to show, the page still says so, and when
  it'll try again.

## 7.58.0

- The home screen "+" is drawn the same way as the calendar now (with
  Glance); it looks and works as before, and the buttons already on
  your home screen stay.

## 7.57.0

- Answering a point Claude isn't sure of quotes it in the note for
  Claude, so Claude reads which doubt it answers, and the app shows the
  answer under that point -- in the strip ("you answered: waiting for
  Claude") and in the whole recap, with Claude's reply. Other notes for
  Claude follow the recap's points, under "Notes for Claude", and the
  Claude page counts those waiting for Claude.
- "Notes for Claude" is their name everywhere, the menu included, so
  "Notes" is only ever your own.

## 7.56.0

- Actions and notes waiting to save now show in the line at the foot of
  the screen too, as event changes do: saving, waiting to try again, or
  stopped at one the server refused (in red, "tap to fix it"). Tapping
  it slides up each, by name, with why it couldn't be saved, to try
  again or drop.
- Plan no longer pops up an error when an action couldn't be saved: the
  line at the foot of the screen says so, and the action's row still
  shows it, to try again, edit or discard.
- The sheet's event changes are headed "Events waiting to save", apart
  from the actions and notes.

## 7.55.0

- The compaction proposal's bar is one row, over its details as one
  block: its time and revision, "Confirm", a button for a note for
  Claude, and a menu with its notes, "Go to it" and "Abandon it". What
  changed since you looked shows by its revision; what's out of the
  ordinary -- waiting for Claude, waiting to save, stopped partway, no
  longer fitting -- still gets a line of its own under it.

## 7.54.1

- Under the hood: the line at the foot of the screen, and the sheet it
  slides up, are no longer just the event changes': anything the app
  keeps you posted on can say something there, the most pressing first.
  Nothing looks different yet.

## 7.54.0

- The Plan page has a Habits pane ("build") where the Traits pane was: every one
  of your habits, in its action's color, with its action or group, its
  health and its last 8 days. Starred habits come first. Tap one to open
  it, use its menu to archive or restore it, and "+" to add one. Search
  finds habits by name, action and note, and archived habits show only
  when asked for. Above the list, the time in the summary's window: by
  habit, and by each habit's health (on track, needing attention, off
  track, not scored yet), with the rest as "No habit".
- The traits are now under Self in the People pane, with everything the
  Traits pane had except its search: scores and trends, each trait's
  menu, "Trait" to add one, and archived traits on request. Self's
  "All habits and scores" button is now a person icon in Self's head,
  beside their health: it opens your page, folded away or not.
- Self's page no longer lists habits: they're in the Habits pane.

## 7.53.1

- Claude's recap: tapping a point opens the whole recap, and the button
  beside it is gone, leaving the point more of the row.

## 7.53.0

- A home screen calendar for Android: your events from now to the next
  few days, under a header for each day. It always starts at now:
  what's over drops off as it ends, the event that's on is in bold, and
  it's kept up to date as the app or its background fetch gets the
  events. Tapping an event opens Events on it; tapping a day, that day;
  tapping the header, now. Its "+" adds a note, like the "+" widget.

## 7.52.0

- Claude's recap of a compaction proposal: what it did, and what it isn't
  sure of, in its own words -- bold, lists and all -- after a short
  overview. It's the first page under the proposal's bar, stepped
  through point by point, the events each point names outlined on the
  timeline and the notes it names marked; the button beside a point
  opens the whole recap, where each event and note it names is a chip
  that goes straight to it, and a point Claude isn't sure of can be
  answered in a note for Claude. A point about something you've changed
  since Claude wrote it says so.

## 7.51.1

- Events: "Go to now" puts now a fifth of the way down the screen,
  not a third, so more of what's ahead shows.

## 7.51.0

- What the background fetch keeps shows as soon as you're back in the
  app: the server's answers are each kept apart and read afresh, so the
  app sees what the fetch kept -- the proposal, say -- even while it's
  been running all along, and neither puts back an older answer over the
  other's. Back in the app, the Events page shows the proposal fetched
  meanwhile at once, while it asks the server again.
- An action renamed, approved or otherwise changed shows so on every
  page as soon as it's saved -- the Events page included, which kept the
  actions as it last fetched them -- and confirming a proposal fetches
  the actions again, with any it made or approved.

## 7.50.0

- A compaction proposal leaves the Events page as soon as it's confirmed
  and applied -- or abandoned -- and doesn't come back: a load asked for
  before it went through, answering with it still open, no longer shows
  it again. Gone as the banner says so, even when the background task
  confirmed it; and the proposal kept for next time is forgotten, so it
  isn't shown again as the app opens.

## 7.49.0

- Diagnostics' App pane says how many errors there are and shows the
  newest; **See all** opens the list on a page of its own, each still
  opened to read in full and copy.
- Slow frames aren't recorded while Diagnostics is open: its own graphs,
  drawn again as each frame was recorded, recorded more, on and on -- the
  graph filling with them at its right edge, jittering.
- Opening or closing an action group no longer builds every row again:
  each row is kept by its action, and one that shows nothing new isn't
  built again at all.

## 7.48.0

- Plan's Actions, Traits and People panes open faster, and don't freeze
  while they load:
  - The trait scores are worked out off the UI thread, on another
    isolate (on the web, in a task of their own), and only when what
    they're from changes -- not each time the traits, people, actions,
    habits or a day's events are loaded again, alike. Meanwhile the panes
    show them as they were, with the thin bar along the top.
  - The events kept change version only when a day's events do.
  - The time on actions is split once for the summary and the rows, and
    only when the window, events, actions or statuses shown change; the
    Actions pane is built only while it's shown, and the actions shown
    worked out once per change.
  - The People pane measures everyone's time once, not once a person;
    the Traits pane gathers its scores once, not once a trait.
  - Splitting time among events sweeps through them in order, rather
    than looking at every event for every stretch.

## 7.47.0

- Diagnostics' App pane times the app's own work on the device, to find
  what makes Plan slow: its **slow frames** (over 16 ms, those while Plan
  is open apart, freezes over 100 ms red), each **visit to Plan** from
  opening to loaded -- the trait scores, the time on actions and people,
  and the page's rebuilds, each its own, under the time spent waiting --
  and each kind of **work on the device**, with why the trait scores were
  worked out again each time.

## 7.46.0

- An event on the Events page shows its actions' diamonds, overlapping
  in their colors, by its length and priority chips at the top right.
  Below its summary it lists as many of its actions' names as its time
  leaves room for -- an event is no longer drawn taller to fit them
  all.
- Settings picks the snap grid from a menu, in place of radio buttons.

## 7.45.0

- The Events page's list buttons -- Keep, Push up, Push down and Cancel
  -- are tucked behind a checklist button beside go-to-new, with a dot
  while any list has events; it brings them out above ✕ and ✓, shaded
  while they're out, and they tuck away again when picking for one
  ends, and each time a box comes up.
- With just the one cursor placed, ✓ cancels the events in the Cancel
  list, asked as ever which count against follow-through ("Cancel an
  event?", not "to make room": nothing's made). It no longer splits the
  event the cursor is in; making an event over part of one does that
  job, and a box's first cursor still splits what it's placed in.
- Go to now sits flush right, where go-to-new is with a box up.

## 7.44.0

- An edit of the proposal that changes what an earlier compaction
  recorded -- sleeping in past a confirmed morning, say, pushing the
  start of what came next -- asks "Change history?" first, rather than
  being refused. Approved, it's sent with the server's
  `allow_compacted_changes`, which keeps to it in every revision after.
  One the app couldn't tell, refused, offers **Change history** from the
  changes waiting. Needs the server's `amend_proposal`
  `allow_compacted_changes`.

## 7.43.0

- Diagnostics' **App** pane: the app's own health, recorded on the device,
  by the app and its background task both. Its tool calls -- each one's
  whole time, retries and the network included, a line for the app's and
  one for the background task's, failed ones dotted red, the last 100 of
  each tool kept -- filtered and summed up as the server's are; how many
  changes waited to save in each outbox, stacked, over time; and the last
  20 errors, in full, to copy: failed calls, and errors the app didn't
  catch, with where.
- Diagnostics' zoom buttons keep the latest in view, on the right, rather
  than the middle.
- Fixed: what the background task's changes to the proposal came to was
  only said once the app had gone to the background and come back, not
  as soon as it came back.

## 7.42.0

- **Diagnostics**, in the ⋮ menu: the server's health, from its
  `get_health`. Graphs of its tool calls -- each one's own work, with
  auth and transport stacked on top, failed calls dotted red -- its
  memory, and its restarts, over the last day, week or everything, the
  latest on the right. Pick which tools' calls (reads, writes, an area,
  one tool), and each call or the mean, median, 95th percentile or max
  of each 15 minutes, hour, 6 hours or day; each graph sums up what's in
  view. Pinch, or tap the buttons, to zoom all three in together, in
  time; scrolling scrolls the page. An **App**
  pane, swiped to, is for the app's own metrics, later.

## 7.41.0

- Fixed: changes waiting to save could be lost, or sent twice, when the
  app and its Android background task were both at them -- the app
  coming back while the task ran, say. Each wrote what's kept on the
  device whole, from what it had read, overwriting what the other had
  written meanwhile: a change just made, or one's claim to be sending
  one. Now each change to what's kept holds a lock both share, and a
  change waiting is claimed for sending only if no one else has it.
- Sent again after an attempt nobody heard back from, a cancel isn't
  refused as made already, nor is an event a move splits off, or one an
  edit of the proposal creates, made twice.
- A sender that took too long to hear back, its change since claimed by
  the other, leaves it to the other.
- The app and the background task take turns: neither takes a change to
  send while the other's sending one, of notes, actions or events.
- A change being sent says who's sending it -- "Sending, by the
  background task…" -- in the changes waiting, and on the notes page.

## 7.40.0

- What a new or moved event's Keep list starts with is set in Settings,
  as rules: historical events -- every one that ended by the last
  compaction, kept unless told otherwise -- or the last of them; and
  the previous or next event, from the cursor (or the event moved),
  with an action or one in a group: "Next event with Sleep", say. Never
  the event the cursor's in, nor the one being moved.

## 7.39.0

- A new or moved event's box always trims the events in its way --
  splitting the one its cursor was placed in -- unless they're in a
  list, which take the place of its modes. Beside ✕ and ✓: **Keep**,
  **Push up** over **Push down**, and **Cancel**, each with a dot while
  it has events. Tap one to pick events for it -- any on the timeline,
  the days either side too -- each tap picking or unpicking one, ringed
  and marked with the list's icon; ✓ keeps them, ✕ or back puts the
  list back. The mode says which list, at the lower left.
- Events to keep stay as they are: the box, and what it pushes, go no
  further, its "+" greyed out. Those to push up or down are moved whole
  to just above or below the box when it -- or what it pushes -- reaches
  them, one after another, trimming what they run into without moving
  it. Those to cancel are cancelled. Pushing down the event the cursor
  was placed in puts the rest of it after the box, as splitting and
  pushing did.
- While picking, the box's buttons step aside, so taps reach the events.
  The overwriting pulse, too, holds still with animations turned off.

## 7.38.0

- The mode the Events page is in -- placing a cursor, creating an event,
  editing one, extending the compaction window -- is named at its lower
  left, over its icon, the newest on the left. Android's back leaves the
  mode, as ✕ does, undoing what was done in it, before it leaves the
  page.
- Placing a cursor inside an event, ✓ splits that event there -- the
  rest of it a new event -- and does nothing else, through the changes
  waiting to save as ever.
- A cursor's snap labels go outside the box: above its top, below its
  bottom. On the end of one event and the start of the next, "end of"
  is above "start of", as on the timeline.

## 7.37.0

- Confirming, finishing or abandoning the proposal, and leaving or
  withdrawing a note for Claude, wait to save like any other change:
  offline, they go when they can, even with the app closed. One the
  server refuses stops the queue there, to deal with. Once confirming,
  finishing or abandoning it waits, nothing more of it can be changed.
- What came of them is said over the proposal until you tap OK: a
  confirm recorded, planned again as a new revision to confirm, or gone
  to Claude.
- An edit of the proposal is sent from the revision you were looking at
  when you made it, not the one the edit before it made, so the server
  says which of Claude's newer changes it replaced -- and now the app
  does too, over the proposal, those events marked.
- Dropping a change to the proposal offers to drop those of it made
  after it too.
- A note for Claude, or abandoning, isn't made twice after an attempt
  nobody heard back from; a confirm finishes applying instead.

## 7.36.0

- A cursor's time, tapped -- and the compaction window's end's, from
  its settings -- is set in a dialog of its day, hour and minute, each
  with a "+" above and a "−" below stepping it by one. The day is the
  day shown ("+0") or the one before or after; a minute past 59 carries
  into the hour, and an hour past 23 into the day, either way.

## 7.35.0

- A new or moved event's box has no anchor any more: its cursors are its
  top and its bottom, alike. Each is labeled with its corner (┌, └) and
  its time, and under it, what it's on -- "end of Lunch", "start of
  Work" lined up over another, "note: …", faded to fit -- with scissors
  while it cuts into an event. Its time, tapped, is typed in.
- The box has one mode, not one for each cursor: it trims the events in
  its way, unless another is picked -- keeps clear of them, cancels them,
  or pushes them -- its icon on it but for trimming. Tap the box to
  change it. The switch, and each cursor's settings, are gone; trimming
  and pushing, and splitting and pushing, come back with lists of events
  to push.
- The box is dragged by itself, not a handle; once it's made, a tap on
  the timeline leaves it be. The "+", "−" and arrows are all one size,
  bigger and further apart, and the cursors' handles twice as wide.
- What a cursor stops at besides the grid -- events' edges, notes -- is
  set in Settings, for every cursor.

## 7.34.0

- The changes waiting to save open from the app menu too, as **Changes
  waiting to save** -- with how many, when there are any -- not only
  from the line at the foot of the screen, and so also when nothing's
  waiting: to see that everything's saved, or to pause the queue ahead.

## 7.33.0

- Which routines a proposal is expected from is now up to you: on
  Background updates, each routine's time has an **Expect proposal**
  button. The label no longer decides it, and none is expected until
  you say so.
- A proposal has come once one is open through a time after the
  routine ran (as far as Claude's own revision runs, not as you
  extended it), or a compaction was confirmed since. Whether there were
  notes to compact no longer matters: Claude proposes the calendar as
  planned when there are none.

## 7.32.0

- The open compaction proposal is kept on the device, and the
  background fetch fetches it: the Events page shows it at once, as it
  was kept, while it asks again.
- After a compaction routine (one whose label says "compaction"), if
  its proposal hasn't come, the background fetch checks again every 15
  minutes, for up to 3 hours. It's waiting when no new revision has come
  since the routine ran and there are notes from before it to compact.
- On Background updates, under **Timing**: how long after each routine
  to fetch (10 minutes, unless it's changed), and how often to check
  again until a proposal comes, or not to.

## 7.31.0

- A compaction proposal can be extended from the app, past where
  Claude's revision ran to: tap its "through" tab, now with a pencil,
  for the end's cursor -- its anchor fixed at Claude's end -- drag it,
  step it to its next stop, or type its time in its settings, and
  **Extend**. It's never cut short, nor extended past now. The notes it
  takes in are added to the events they fall within, as yours, with a
  badge of their own and saying so; the stretch is tinted apart,
  headed "extended by you". Needs the server's `amend_proposal`
  `through` and `claude_through`.
- Fixed: a cursor on an event from the server -- moving it, say -- didn't
  step: its "+" and "−" did nothing, as its stops were worked out in
  local time and the server's times are in UTC. And keeping events, a
  "+" against one is greyed out again.

## 7.30.0

- A new or moved event's cursors are its **anchor**, where it was
  started, and its **end**, each with a mode of its own in place of the
  six that went for the whole box. The anchor keeps clear of the event
  it's in (the default), trims it, cancels it, or splits it, the rest
  going right after the new event and pushing along what it runs into.
  The end keeps the box out of other events (the default), trims them,
  cancels them -- but the anchor's -- or pushes them along, earlier for
  a box drawn upward. Each is kept for the next event; a move starts
  out pushing.
- Before there's a box, the anchor has an arrow either side, stepping it
  to its next stop, and a "+" either side, making the box that way.
  Once there's one, each cursor has on its outside a "+" and a "−", its
  settings, and -- the anchor -- the switch, marked with an anchor,
  that makes the end the anchor. Keeping, a "+" against an event is
  greyed out. The cursor last touched is drawn bolder, and its buttons
  win where two cursors' would overlap.
- A cursor's settings, in a sheet: its mode, what it stops at besides
  the grid, and its time, typed in a dialog with its date.

## 7.29.0

- A cursor on the Events page stops at the next stop, not an hour on:
  the grid's next line, or an event's edge or a note before it. "+"
  once from a new cursor makes a quarter-hour event, or one up to the
  next edge or note. A dragged cursor snaps to an edge or a note it
  comes near, and otherwise to the grid. "−" never shrinks an event to
  nothing.
- While a cursor is up, the edges and notes it stops at are marked on
  the timeline, pulsing -- steady with animations turned off.
- What each cursor stops at is kept on the device, for each of a new
  event's ends; changing it comes with the cursors' own settings.

## 7.28.0

- A Settings page, from the menu: the grid the Events page's cursors
  snap to, every 5, 10, 15, 30 or 60 minutes, or none, to stop at any
  minute. It's 15 minutes until changed, as before, and kept on the
  device.

## 7.27.0

- A change the server refused names the events it's about, in place of
  their ids: "“Breakfast” (7:00 AM)", on its day if that's not today,
  or "an event at 9:15 AM" for one the app hasn't loaded (a series'
  instance says when it was to start). Each event named has a "Show"
  button that closes the sheet, goes to it on the Events page and
  rings it, pulsing, for a moment.

## 7.26.0

- A person's page sums up their events: how many in its window and
  their time, the most recent and the oldest. "All events" opens every
  one on a page of its own. The events cancelled against their
  follow-through are summed up the same way -- how many, the time they
  were planned for, the most recent and the oldest -- with "All
  cancelled events" for the lot.
- On the timeline, where events overlap, that time is tinted red and
  labeled "overlap". It only shows them; nothing else changes.

## 7.25.0

- A new event's dialog has what an event's has: who it's with and for,
  and its location, each picked in a sheet, in place of the free-text
  location, and its notes. A new event in a compaction proposal can
  name the people and locations the proposal adds.

## 7.24.0

- Making room no longer cancels events without asking whether that
  counts against follow-through. Moving or adding an event over others,
  or clearing their time, in "Overwrite and trim" or "Overwrite and
  cancel", asks first: each event it would cancel is listed, as a change
  of plan unless you turn it on as a commitment dropped. "Keep them"
  calls the change off, leaving it as it was. The same goes in a
  compaction proposal's band.

## 7.23.0

- On Android, the app fetches in the background, so what it shows is
  fresh when it opens: 10 minutes after each time Claude's routines run
  (compacting notes, answering the notes left on a proposal), and
  otherwise every 6 hours. Each fetch gets the notes and when they were
  last compacted, every action, trait, person, location and habit, and
  the week either side of today's events.
- The routines' times come from the server (`get_compaction_schedule_
  hints`), where the routines set them; the app only shows them. A
  "Background updates" page, from the menu, lists them -- each with when
  the app updates after it -- says plainly that it otherwise updates every
  6 hours, and when the next update is, and what the last did. A server
  without the times leaves just the 6-hourly updates.

## 7.22.0

- The People pane has no search: with Self and three people on it, there's
  nothing to search for. Everyone's page, from "All people and circles",
  keeps its search.
- The pane's second section, the three people you prioritize, is now
  just "People", and its "+", adding a person or a circle, is in that
  heading.
- Everyone's page sorts from a button of an up and a down arrow, not one
  that looked like it lined up text.

## 7.21.0

- A Time spent part says its target in hours and minutes -- "1h 20m of
  guitar every 7 days" -- and so does how its score was reached: "45m of
  1h 20m in the last 7 days". Its field is "Target time", and its hint no
  longer speaks of minutes.

## 7.20.0

- Changes to events, and to the open compaction proposal, no longer wait
  for the server: a dialog closes as soon as it's saved, and the change
  is shown at once, marked "Waiting to save", while it's sent in the
  background -- in the order made, kept on the device across restarts,
  and sent by Android's background task too. That covers editing,
  cancelling, adding and moving events, and every edit of the proposal.
- A line at the foot of every page says while any are waiting: saving,
  paused, trying again later, or stopped at one the server refused.
  Tapping it slides up the list of them, to pause or resume the queue,
  try again now, edit one (a change to an event, a new one, or a cancel)
  or drop one. One refused stops the queue there, saying why, as what
  comes after may depend on it; one refused as changing history can be
  approved from there.
- What a change waiting changes can't be changed again until it's saved:
  an event it cancels or adds not at all, and the fields it sets -- its
  title, its time, its actions -- not until then. Its dialogs say so, and
  those fields don't open; a change that would touch them says which
  change it's waiting for.
- A proposal can't be confirmed while edits of it are waiting, so what's
  confirmed is what's shown.

## 7.19.0

- The Events page's day summary opens on its top actions, then the
  top-level groups they're under -- now just "Top-level" -- then the
  time by priority.

## 7.18.0

- A trait is added or edited on a page of its own, as a person or a
  habit is, with room for its definition and its parts. So are someone's
  own parts for a trait, or a habit's.
- Time spent's target is in hours and minutes: written as you'd say it
  ("1h 30m", "90m", "1:30"), or set with steppers, an hour or 15 minutes
  at a time. It's still kept in minutes.

## 7.17.0

- A person is prioritized by a star, as a habit is focused on: on their
  page, and as they're edited. It still applies at once, on this
  device, and stops at three; their menu does it too.
- Editing a person or a habit, or adding one, opens a page of its own,
  not a dialog: the fields down the page, with room to write what
  matters to someone, or what a habit's for. Save is in its bar, beside
  the star; its close button calls it off.

## 7.16.0

- The People pane is two sections, one over the other, each folded away
  by tapping its head and open to start with:
  - **Self**, with your relationship health and its last 8 days in its
    head, and the two habits you focus on, each with its health. "All
    habits and scores" opens your page.
  - **Prioritized people**: the three you keep in front. "All people and
    circles" opens everyone, as the pane listed them before.
- A habit's star, on its page or your list of habits, focuses on it; a
  person's menu prioritizes them. Both are kept on this device only.
- Each person says their time with you in the summary's 24 hours and 7
  days -- in time or as a share, back or on, as the summary is set -- and
  the last event with them, or, looking on, the next.
- Everyone can be sorted, either way, by relationship health, when last
  (or next) seen, or time in the 24 hours or 7 days; Self stays first.
- The pane's search finds anyone, prioritized or not.

## 7.15.0

- A series' dialog picks who its events are with and for, and where they
  are, as an event's does: in a sheet up from the foot, shown after a
  person and a pin, in place of its free-text location (still in
  Details). What happened stays each event's own.

## 7.14.0

- Habits are scored, as people are: each trait that applies to one, for
  each of the last 7 days, from your events with its action -- or any
  action under its group, as the tree is now -- Claude's judgments of
  them for the habit, and the cancellations that count against it. A
  part that reads events done for someone is left out, and a trait with
  no other part isn't scored for it.
- A habit's page shows its health -- on track, needing attention or off
  track -- with its last 8 days; each trait's score, with its trend,
  tapping one for how it was reached; and its events.
- An event's notes name Claude's judgments of it for a habit by the
  habit: "Practice guitar (habit)".
- People score as before; a trait's health is still everyone's mean,
  without the habits.

## 7.13.0

- Habits: what you want to do well, each about one action -- or every
  action under a group -- and held to traits, as a person is: every
  active trait, or those picked, with parts of its own for any (a rubric
  for this habit alone, say). You're at every one of its events, so a
  part that reads events done for someone is left out, and one that
  counts an action outside it is warned of.
- Self's page lists them, each in its action's color, under Habits;
  "Habit" adds one. Tapping one opens its page: its action or group,
  what it's for, its traits, and what was cancelled that counts against
  its follow-through. Its pencil edits it -- its name, action or group,
  note, traits and status.
- Self, in the People pane, says how many habits they have.
- Habits come from the server's habit tools. A server without them shows
  none, and nothing else changes. Scores come later.

## 7.12.0

- In an event's dialog, its actions, who it was with and for, and its
  location are picked in a sheet up from the foot of the screen, as a
  note's is, with a search and the room to show what it finds: the
  actions as before, from the tree; who in a tab each -- with, and for;
  and the location from the list, a new one added there.
- Who takes the free-text location's place, in a line after a person,
  e.g. "With Sam · For Priya"; and the location, by its name after a
  pin. The free-text location isn't shown. The row of notes -- now after
  a note and pencil, not sparkles -- keeps the notes and Claude's
  judgments, and opens just the notes.
- The description is written in a sheet up from the foot, too.
- The actions are after a plow, drawn, not a flag.

## 7.11.0

- Every failure talking to the server is shown the same way: a sheet
  that slides up from the bottom, saying what couldn't be done and why
  in plain words -- couldn't reach the server, it took too long, it's
  having trouble, it said no (in its own words), or you were signed
  out. When trying again might help, it offers to. It replaces the
  error snackbars, and the errors written inside dialogs (a dialog
  stays open, as you left it, under the sheet). Something saved in the
  background that failed says so in the same sheet.
- A page that couldn't load says so the same way everywhere, with a
  "Try again" button.
- Retries are handled in one place, the connection to the server: a
  session the server forgot is started again, and a call that never
  reached the server is sent again, for any call. One that may have
  reached it -- the connection reset, a timeout, the server having
  trouble -- is sent again, up to three times, only if it only reads;
  for one that changes something, you decide, from the sheet.
- Background saves treat the server having trouble (a 502, 503 or 504)
  as something to try again, not a refusal.

## 7.10.0

- Under a compaction proposal's bar, its details, in pages swiped or
  tapped between, folded away like the day's summary: its notes, its
  follow-through, and what it adds. Each shows one at a time, with
  arrows to the one before or after, scrolling the timeline to it.
- Follow-through: how many of its cancels count against follow-through,
  of how many. Each cancel says whether it does, and against whom -- or
  that it's a change of plan -- outlined on the timeline; its switch
  says otherwise. Tapping a cancelled event, or a cancel there, shows it
  in full: when, who said so, and everyone it counts against, with the
  switch, putting it back as planned, and a note for Claude about it.
- Added: each person, action and location it adds -- named, not by the
  ref it goes by until it's made -- with what tells it apart, and the
  events it's at, outlined. Settle it: make it now (corrected, if need
  be), say it's one already here, or drop it; put it back as Claude
  proposed it; or ask Claude about it.
- An event in what happened, to confirm, takes the same edits as one in
  the plan: its whole description -- not only added to -- its location
  and its priority too. A priority can be set, not cleared.
- In an event's dialogs, and on its card, what a proposal adds is named,
  marked new, and offered among the people and locations to pick.

## 7.9.0

- The box's "+" buttons stretch it an hour at the end they're on: "+"
  above, earlier at its top, and "+" below, later at its foot --
  whichever cursor is there. (They moved the other cursor, which could
  shrink it.) Keeping events, a stretch stops at the event before, or
  after. Dragged, a "+" takes that end with it.
- Beside each, a "−" shrinks it an hour from that end, to no less than
  a quarter hour: "−" above, from the top, and "−" below, from the foot.
- The other cursor has a "−" and a "+" of its own, on its outside: the
  box shrunk and stretched at that end, as by the cursor's.

## 7.8.1

- The sample data's events no longer overlap: the events with people,
  and the plans, take their time out of each day's routine -- Work split
  around a call, TV cut short by guitar practice, and the like.

## 7.8.0

- Compaction proposals, on the Events page. While Claude has one open --
  what it says happened since the last compaction -- it's a band over the
  timeline, tinted and outlined, to confirm, ending at a line saying
  through when. Each event in it says what the proposal does to it --
  moved, and where it was; new; cancelled; renamed; new actions or facts
  -- and whether Claude or you decided it. Those changed since you last
  looked have a dot.
- Its notes are drawn across the band, over the events, each with a
  badge saying what became of it: added to an event, setting an event's
  start or end, or left out. Under the bar, one of them -- its time, its
  text and what became of it -- is highlighted on the timeline, and
  arrows go to the note before or after it, scrolling to it. Before the
  first, as context, is the latest note the last compaction used, with a
  check: there to see, not to change.
- Saying what a note is for: its pencil (or tapping it) asks. Add it to
  the event it falls within -- or, for one that sets an event's start or
  end, to that event -- or to another of its day's; leave it out; put it
  back as Claude had it; or ask Claude about it, in a note for Claude
  about that note. Which you said, and which Claude did, is shown with
  it. A note's edge stays where it is whatever it's added to.
- Edits to the events in the band edit the proposal, not the calendar:
  moving (pressing and holding, too), resizing, cancelling or adding one,
  or setting its actions, people or location, with what that does to the
  events in its way. A cancelled one can be put back as planned. One the
  server refuses stays in its dialog, to fix.
- A bar above the timeline confirms it ("Confirm ... happened as shown"),
  or leaves a note for Claude, about one of its events or all of it.
  While a note's open it's waiting for Claude, and can't be confirmed;
  its notes show Claude's replies, and an open one can be withdrawn. If
  the calendar changed since it was planned, it says what changed and
  asks to confirm again; if it can't be planned any more, it's handed to
  Claude; if applying it stopped partway, Retry finishes it. Its menu
  goes to it, or abandons it.
- The sample data has a proposal open.

## 7.7.0

- While a new event's being made, or one moved, on the Events page, the
  day before is stacked above the day shown, and the day after below --
  shaded, with a line at each midnight saying which day's which -- so
  the box can run across midnight, and events can be pushed on into the
  next day. What's on screen stays where it is as they come and go.

## 7.6.0

- Pressing and holding an event on the Events page moves it: the box a
  new event is made in comes up around it, pushing the events in its way
  to start with (its drop-down picks another way), and saying, by its
  cursor -- on the side away from the box, to read however short it
  is -- which event it's moving; the event is faint where it was. ✓
  saves the move, with what it does to the events in its way, in one go;
  ✕ leaves it be. After it, a new event treats the events in its way as
  it did before.
- A button on the box's cursor switches its two cursors: the box goes
  the other way from the cursor -- pushing the other way, pushing -- an
  arrow pointing from where the cursor was to where it's gone, and the
  cursor pinging there. If there's no room that way, it says so instead.

## 7.5.0

- Three more ways for a new event to treat the events in its way, in
  its drop-down, each pushing them along, their lengths kept, into the
  free time beyond -- as far as the day has room: the box is no longer
  than leaves it that. Where they go is outlined while the box is up.
  - **Trim and push**: an event the new one starts inside of is cut
    short there.
  - **Push**: like Keep, the cursor snaps out of an event, to its nearer
    edge -- which can be between two events that meet.
  - **Split and push**: an event the new one starts inside of is split
    there, and the rest of it pushed along after the new one.
  The box pushes the way it goes from its cursor: later, or earlier.
  Its trash makes the room without a new event.
- In the drop-down's dialog, each way's icon is beside its radio, ahead
  of its name, and only the one picked says what it does: tapping
  another picks it, and tapping it again, or Done, settles on it. Trim
  and push has scissors over its push, and Split and push a zipper
  coming open over its.

## 7.4.0

- Keeping events, when the new event's box is moved to fit into free
  time, an arrow points from where it was put to where it went, then
  fades.
- While making an event, a button above ✕ and ✓ scrolls the box back
  into the middle of the view.

## 7.3.1

- Changing a group's priority, or anything else about it, is saved: it
  was sent as an action's change, which the server refused, leaving the
  group stuck on the failed save. One stuck that way goes through when
  it's retried.

## 7.3.0

- Overwriting comes in two kinds, in the new event's drop-down:
  **Overwrite and trim** shortens or splits the events in the way (and
  cancels one it covers whole), as overwriting did; **Overwrite and
  cancel** cancels every event the new one touches, whole -- its shadow
  stretching past the box to cover them, while the new event keeps the
  box's times.
- Overwriting events, the new event's dialog has a trash can at its top
  right: rather than making the event, it clears the time -- trimming or
  cancelling the events under the box, as the mode says -- after asking.

## 7.2.0

- Events are added from a **+** on the Events page, in place of the zoom
  buttons (pinch to zoom); tapping a blank space does nothing. The +
  puts a cursor at now (or the middle of what's in view). In its middle,
  a + with an arrow down, below it, puts a second cursor an hour later
  each tap, and a + with an arrow up, above it, an hour earlier -- or
  either is dragged to where the second cursor goes. The event is
  always between the two cursors, in a box; each cursor's handle, at its
  right, moves it alone, and a bigger, fainter handle in the box moves
  it whole, as does tapping the timeline -- an event too, which doesn't
  open while the box is up. ✓ opens the new event; ✕ stops.
- Beside them, a drop-down picks whether the new event keeps clear of
  the events already there or overwrites them. Keeping them, the box
  fits into free time: a cursor in an event moves out of it, an end
  stops at the next event, and the box moved whole goes to the nearest
  free time it fits in that day (or fills the nearest, if none's long
  enough).
  Overwriting, its shadow is tinged red and slowly pulses where it would
  take time from events, and saving shortens, splits or cancels them (as
  a change of plan, not against follow-through) in the same batch as the
  new event.

## 7.1.2

- Traits judged from what matters to a person (the seeded Thoughtful, for
  one) are scored again: the app knows the server's "what matters" fact
  (time-tracking-google-calendar-mcp#139), so it no longer leaves their
  judgments out as having a fact it doesn't know. The trait editor can
  pick it too.

## 7.1.1

- An action picker opens at once: the Events page's pickers list the
  actions the app already has, and the Plan page's those it shows, rather
  than loading every action from the server each time a dialog opens.

## 7.1.0

Needs a server with the priority colors tools
(time-tracking-google-calendar-mcp#152).

- Priorities are shown in the server's colors, its priority labels'.
- The Actions pane's "Priority colors" changes them. Actions and groups
  without a color of their own change with them.

## 7.0.1

- The code says actions, not goals, throughout: nothing changes in use.
  What older versions saved on the device (actions waiting to be saved,
  and the Plan summaries' choices) is still read.

## 7.0.0

Needs a server whose event tools take batches and move nothing to make
room (time-tracking-google-calendar-mcp#151).

- Creating, changing and cancelling an event go through the server's
  batch tools. The server never moves other events to make room: a
  change that would overlap one is refused, as the app already kept
  times clear itself.
- Changing or cancelling an event compaction has already recorded asks
  "Change history?" first, and goes through only if you agree.
- Fixed time, fixed duration and minimum duration are gone: they only
  ever steered the server's reallocation, which is gone too. An event's
  summary no longer has a Fixed/Flexible time switch.

## 6.9.1

- The Events page and its dialogs say actions, not goals, which are
  gone: "Add actions" and a priority "From its actions" on an event, the
  action picker ("Search actions", "Primary action", "Show 2 inside"),
  and the day summary's "Actions" and "Top-level groups" pages, with
  time on no action as "No action".

## 6.9.0

- What the app loads is kept once, for every page: the events, day by
  day, in the store the traits are scored from -- the Events page's days
  and the Plan summaries' windows among them -- and the actions, the
  notes not yet compacted and when notes were last compacted, which the
  Notes, Events and Plan pages each used to load and keep apart. A page
  shows what another loaded at once, while it asks the server again.
- The events are no longer kept apart for the first day the Events page
  shows: every day the app has is kept from run to run.
- Fixes what was kept from the last run sometimes being lost when two
  pages asked for it at once.

## 6.8.1

- Sliding between days on the Events page draws a day the app already
  has as it slides in, rather than a spinner that its events then pop
  into; and a day the app loads while it's showing (as it opens, say)
  shows at once.

## 6.8.0

Needs a server that lists each person's cancelled events
(time-tracking-google-calendar-mcp#150).

- Follow-through is scored again, in the app: each event the user
  cancelled that counts against someone, as the server lists it with
  them, costs its penalty, and each day with an event kept with them wins
  its recovery back, as the server scores it.
- A person's page lists those cancellations, newest first: when each was
  planned, what was to be done, whether they were to be there or it was
  for them, when and how it was cancelled (it didn't happen, or was
  deleted), and the traits it counts against.

## 6.7.0

No longer needs the server's daily trait scores.

- The traits' scores are worked out in the app, from the events and
  Claude's judgments of them, as the server scores them: each person's
  score of each trait for each of the last 7 days, each trait's health,
  and each person's and circle's relationship health and history. Their
  pages show what's behind each score, with the events. Follow-through
  isn't scored: the server doesn't list cancelled events.
- As it opens, the app loads the week either side of today, and any
  earlier (or later) day the traits read that it hasn't kept from an
  earlier run. The Events page shows those days at once, and what's saved
  there changes the scores straight away.
- The sample data's scores are worked out from its events the same way.

## 6.6.0

- "Count against follow-through" starts on when confirming a
  cancellation: turn it off when the plan merely changed.

## 6.5.0

Needs a server whose delete_event takes counts_against_follow_through
(time-tracking-google-calendar-mcp#148).

- Cancelling an event goes through the server's delete_event, the one
  way it cancels events now, rather than saving it as cancelled.
- Confirming a cancellation offers "Count against follow-through": on,
  it lowers the follow-through of whoever a trait tracks the event for --
  a commitment dropped. Off, as it starts, it's just a change of plan.

## 6.4.0

- The Events page loads everyone, every location and every trait as it
  opens -- shared with the Plan page, and kept from the last run -- so an
  event's details name who it was with, where, and its judgments at once,
  and its "What happened" dialog lists them without waiting.

## 6.3.0

Needs a server with daily trait scores
(time-tracking-google-calendar-mcp#140).

- A trait's page shows its overall health below its parts -- the last
  day's score, the mean of everyone scored by it, and its trend -- in
  place of who it applies to.
- Traits' scores come from the server's daily scores, so they show
  against the real server, not just the sample data. Tapping a person's
  score for a day shows how each part's was reached.

## 6.2.0

- The Plan page keeps what it loaded while you're elsewhere in the app,
  and what it loaded last run, so it no longer goes blank while you move
  around it. Landing on it loads every pane at once.
- Tap a group to open or close it. Tap an action to set its priority and
  color; "Details" opens the rest.
- The time summaries are back, above the search on the Actions pane, with
  each action's and group's time in its row again. The client now works
  them out from the events. New on the People and Locations panes: time
  by person, by circle (people in none are "Individuals") and by location.
- The summaries measure from the last compaction by default; move them a
  day at a time, or look at the 24 hours and 7 days after instead of
  before.
- Tapping a trait opens its page; its pencil edits it.
- The Events page shows when notes were last compacted again.

## 6.1.0

- The Plan page swipes between panes -- Actions, Traits, People and
  Locations, in that order -- or picks one from its tabs, and each has a
  search. Searching actions shows those found in their groups.
- On the Actions pane, only a swipe right opens or closes a group: a
  swipe left goes on to the next pane.
- Actions have no targets, health or history: those are gone from their
  dialog and their rows, as is the Overall goal. Tapping one opens its
  details. Only people have health.

## 6.0.0

Needs a server with actions, people, circles, locations and judgments
(time-tracking-google-calendar-mcp#130 to #136).

- The Goals tab is now **Plan**, in four sections, each folded away or
  opened from its heading: Traits (how to be), People (who), Locations
  (where) and Actions (do).
- Traits are wholly yours: their parts are now *judgments* -- a rubric, a
  rating scale, and the facts Claude judges each event from (actions,
  locations and the notes, histories with a lookback) -- plus counts,
  time spent, continuity and follow-through, which can count one action or
  group. Every part reads events with someone, or done for them. The
  built-in kinds are gone. Traits rate people, not goals.
- People: Self, always, and everyone else, each with a context to tell
  people of the same name apart, in any number of circles, with what
  matters to them, and which traits apply to them -- every active one, or
  those picked, with their own parts for any. A person's page shows them.
- Locations, each with a hint for recognizing it, added, edited and
  deleted from the Plan page, or added from an event.
- Actions are what goals were: a tree, but of groups -- which can't be
  given to an event -- with actions as its leaves. They're proposed (made
  by Claude, to approve from its menu), active, archived or deleted. An
  action's target, health and history, and reordering, are only in the
  sample data for now: the server doesn't keep them.
- What happened at an event is now its facts: who was there with you, who
  it was done for, where, and a note on you and each person there, with
  Claude's judgments of it shown. Relationship health, from gray
  (disconnected) to green (healthy), and people's trait scores and
  histories are sample data only, until the server rates people.
- The Notes page says when a compaction's judgments are still pending.

## 5.16.1

- On the Goals page, a goal with sub-goals and a color of its own again
  shows that color down its whole band, as before 5.15.1.

## 5.16.0

- Cadences. A trait's "Number of events" and "Time spent" parts take an
  activity: they then count only events with them of that activity, such
  as a visit every 21 days or a call every week.
- A goal rated by traits can have its own parts for a trait: in its
  measure, "Customize for this goal" under a trait edits that goal's own
  parts (its cadences, say), starting from the trait's, and "Use the
  trait's" goes back. Its settings list them.
- A goal's traits page shows how it's rated: its traits, their weights,
  and its own parts. The tune button edits them there.

## 5.15.1

- On the Goals page, a goal with sub-goals and a color of its own shows
  that color only on its arrow; its band beneath is dashed in the color
  it'd inherit, so the color no longer runs on down beside its
  sub-goals.

## 5.15.0

- Traits. The Goals page's app bar opens the **Traits** list: each trait's
  name, definition, status, latest score (the mean across the goals rated
  by it) and its last days' scores. Tap a trait to rename it, reword it,
  change its status or edit its parts (each part's kind, settings and
  weight, and a judgment's rubric), checked before saving as the server
  checks it; "+" adds one, and its menu turns it on or off or archives it.
  Tapping a score shows each goal's score behind it, and each of those the
  parts and events behind it.
- A goal's measure can be **Traits**: every active trait, or the ones
  picked, each with a weight, over a window of days.
- A goal rated by traits has **Traits** in its menu: a page with its
  traits' latest scores (tap one for the parts and events behind it),
  what matters to them (editable), its history of activities and places,
  and its events with what happened at each.
- An event's details show **what happened** at it: who it was with and
  for, its activity and place, how creative, how much effort and how much
  attention (0-3 each), what was new, and why. Tap to edit them.

## 5.14.0

- In a weighted measure's editor, a sub-goal's weight can be set aside
  until a day: "Set aside until…" picks the day, and "Then" is what it
  weighs from that day on. Its settings show it as "weight 0 until
  2026-11-05, then 1". The close button makes it a plain weight again.

## 5.13.0

- The Events page's day summary and the Goals page's summary each have
  a toggle by their chevron, % on one half and a clock on the other,
  the one shown filled in. Tapping it anywhere turns each share's
  percentage into its time, such as "1h 30m", and back. Each page keeps
  it as it was left next time.
- On the Goals page, the toggle also decides how "Time spent" shows
  under each goal and on the overall card: "9h in 24h", or "37.5% of
  24h". "Time as a percentage" is gone from the menu; if it was picked,
  "Time spent" shows percentages instead.
- When a summary's titles don't fit beside the toggle and chevron on a
  narrow screen, they shrink to fit.

## 5.12.0

- On the Events page, the strip down an event's left edge is solid all
  the way, no longer dashed where the event is drawn taller than it
  lasts.
- Where two events meet in the same color, or colors too close to tell
  apart, a hairline divides them across the band, along the fill to the
  events, and over their strips.

## 5.11.2

- When the server fails after you sign in, the Notes, Events and Goals
  pages say what went wrong ("Could not load notes", with the server's
  reason) instead of asking you to sign in again.

## 5.11.1

- The web app runs only its own code. It loads its graphics engine from
  its own site rather than Google's, and the published app has a
  Content-Security-Policy: no scripts from other sites, and connections
  only to the server, the sign-in service and Google's fonts. The
  sign-in page's script moved to its own file for that.
- The web app keeps its sign-in only in memory, never in the browser's
  storage, so reloading the page or opening it again means signing in
  again.
- The web app won't run inside another site's page, where that site
  could trick you into clicking it.

## 5.11.0

- The Events page marks each note not yet compacted into the calendar,
  saved or still waiting to be, with a dashed line across like the "last
  compacted" one, but thinner and fainter, as a hint. Zoomed in, each is
  labeled "pending note", like "now" and "last compacted", where there's
  room.
- A "Go to now" button, above the zoom buttons, goes to today with now
  about a third of the way down the screen.
- The Events page goes back to the day, time and zoom it was left on,
  after switching to Notes or Goals, or closing the app, if it's back
  within 30 minutes. After that it opens on today, at now, as before; and
  so it does if it was left on today and it's since become tomorrow.

## 5.10.0

- The Goals page has a summary of the last 24 hours and 7 days under its
  heading: a bar for each, one over the other, with each share's
  percentage of each window. One page splits them by the goals shown,
  so with every goal collapsed it's the top-level goals; expanding a
  goal gives its sub-goals their time, and it keeps only its own. The
  rest of each window is "Not on goals". Swiping it, or tapping a title,
  turns to the windows split by priority, as the server counts it: the
  highest priority among the events at each moment, and the rest with
  no priority. Its chevron folds it away to a quiet "Show summary", and
  it stays folded next time.
- The Events page's day summary folds away the same way, and stays
  folded next time too. It and the Goals page's summary share their look
  and code.

## 5.9.0

- An event's times stay clear of the events either side when you change
  them, and when you make one by tapping the timeline. A start picked
  inside another event moves to that event's end, and an end picked past
  the next event's start comes back to it. A new event tapped just after
  another starts when that one ends, not inside it.
- Start and end each have − and + buttons, either side of the time, that
  take a quarter hour off or add one, up to the events either side, and
  never leaving the event shorter than 15 minutes. Under them, the
  dialog says how much free time there is between the events either
  side.
- In an event's Details, new times that would overlap another event
  can't be saved; it says which event is in the way.
- Saving or creating an event no longer moves, shrinks, splits or
  cancels other events to make room. If the new times would need that,
  nothing is saved, and the server's message says what would have had
  to change.

## 5.8.1

- The home screen "+" brings up the keyboard with the New note dialog
  reliably. It used to miss now and then, when the app's window was
  ready before the dialog's text box: the app asked for the keyboard
  too early and didn't ask again. Now it waits until both are ready.

## 5.8.0

- The Events page opens with a summary of the day above the timeline: a
  bar split by how much of the day went to each priority, with each
  share's percentage under it, and the time with nothing scheduled left
  empty. Swiping it, or tapping a title, turns to the top goals of the
  day, or to the top-level goals they're under: the three with the most
  time, then the rest together, then events with no goal. Where events
  overlap, they share the time; an event with more than one goal splits
  its time between them.

## 5.7.0

- A goal's parent, in its Details, and the goal a measure counts the
  events of ("Another goal") are now picked from the same searchable
  tree as an event's goals, in a dialog that opens on a tap: search by
  any words of a goal's path, or browse the tree, opened down to the
  goal picked now. Tapping a goal picks it; Enter picks the top match.
  The field shows the goal's whole path.
- A goal's parent can no longer be the goal itself or one of its own
  sub-goals, nor an archived or deleted goal, unless it's already the
  parent. "None (top-level)" makes it a top-level goal.
- Enter in a goal search picks what was just typed, even typed fast.

## 5.6.0

- On the Events page, a band beside the priority band, and as wide,
  shows each event where its times put it, in its color: its primary
  goal's, or else its priority's. That color fills the space from its
  piece of the band to the event, and a thin line of it runs round the
  event, in place of the gray bracket and line that marked where a
  moved or stretched event truly is. A cancelled event's are faint.
- Events that meet share one line between them, in the later one's
  color, and their corners there are square.

## 5.5.0

- Tapping a gap on the Events page's timeline (anywhere but an event)
  opens a new, blank event there, with its summary ready to type. It
  starts at the quarter hour you tapped and lasts an hour, or until the
  next event if that's sooner. Set any of its other properties as you
  would an event's, then tap "Create", which needs a summary.
- On a day with no events, tap any time, the "No events." card
  included, to add one there.

## 5.4.1

- Swiping between days on the Events page keeps the time of day shown.
  It went back to midnight after a day that was still loading or had no
  events.
- The hours down the side of the Events page stay still while the days
  slide past them. Each day's own marks, such as the times its events
  start and end, "now" and "last compacted", slide with it.

## 5.4.0

- Picking an event's goals, in its short dialog or its Details, no
  longer means scrolling every goal. The goals picked sit on top as
  chips, the primary goal starred; ✕ removes one. "Search goals" finds
  a goal by any words of its path, e.g. "cook tofu", showing where each
  match sits; Enter picks the top one. With the search empty, the goals
  are a tree that opens only down to the ones picked; the arrow beside
  a goal shows or hides its sub-goals.

## 5.3.0

- On the Goals page, each goal shows its color as a band down the left
  in place of its flag: solid if the color is its own, dashed if it's
  inherited. A sub-goal is indented by one band, its ancestors' bands
  running down beside its own, so its nesting can be seen at a glance;
  dashed bands side by side are offset into a checkerboard, and their
  dashes line up down the page. A goal with sub-goals has an arrow on
  its band, as tall as the goal, while they're hidden, and its band
  widens down into theirs while they're shown.
- Swipe a goal right to show or hide its sub-goals. Tapping a goal now
  always opens it.
- Each active goal's priority shows as a chip after its name, as on the
  Events page: filled if it's set on the goal, outlined if inherited.
- A goal's measure and its event properties are one dialog: its priority
  chip at the top (tap it to change it), then its measure, how it's
  doing, and its color. The "Event properties" choice under each goal is
  gone, and "Measure" in a goal's menu is now "Edit". The choices under
  each goal are now in the order Time spent, Time as a percentage,
  Measure.
- The sample data has a goal three levels deep.

## 5.2.0

- Clearing an event's or a series' priority, location, description or
  minimum duration now removes it, rather than leaving it as it was. A
  priority cleared ("From its goals") makes it follow its goals'
  priority again; the chip says "From goals" until it's saved. A
  series' priority can now be cleared too.
- An emptied summary is no longer a change: every event keeps one.

## 5.1.0

- Tapping an event on the Events page shows a shorter dialog with the
  properties you edit most: its priority as a chip above its summary,
  its times on one line, a "Repeats · see series" chip if it's in a
  series, its location and description (with "Add location" and "Add
  description" when they're blank), whether it's at a fixed time, and
  its goals, each after its colored diamond. Tap one to change it in
  place, then Save. "Details" opens every property, as before.
- The trash can at its top right cancels the event, after asking.
- "See series" opens the series the same way, with how it repeats under
  its summary. Tap that to change the frequency, the interval, the
  weekdays and when it ends. The series' trash can deletes this event
  and the ones after it, after asking; earlier events stay.
- Saving a change to a series says what it may do to its events: set
  each one's properties to the series', except its time, or, if you
  changed the time, move each one to it too, even events you changed
  on their own.
- A series' schedule comes from the server as a structured repeat, not
  RFC 5545 rules.

## 5.0.0

- Goals no longer have a fixed time, matching the server: an event is at
  a fixed time only if it says so itself. The event properties dialog
  and a goal's details no longer offer it, and the Goals page's "Event
  properties" summary shows only a goal's priority.
- An event without a priority of its own takes the highest (lowest
  numbered) of all its goals', not just its primary goal's; the primary
  goal only decides its color.

## 4.12.2

- The Notes page shows the latest compacted note and when notes were
  last compacted as they were last time, while it asks the server again,
  rather than leaving them out until it answers.

## 4.12.1

- On the Events page, an event's duration box says how it's drawn: with
  square corners when the event is drawn taller than it lasts (to fit
  its text), open at the top when it's drawn shorter (pushed down by the
  one above, but ending where it ends), and rounded when it's drawn as
  long as it lasts.
- The last compaction's line is labeled "last compacted", on two lines,
  so it's no longer cut off; the times down the side have a little more
  room.

## 4.12.0

- The Notes page shows the latest compacted note above the notes since,
  smaller and muted with a calendar mark, and under it a dashed line, as
  on the Events page, for when notes were last compacted.

## 4.11.0

- On the Events page, the days slide: drag left or right and the next
  day or the one before follows your finger, already loaded, scrolled to
  the same time of day; the arrows slide too. The days either side of
  the one shown are loaded in the background to be ready.
- "now" and "last compaction" are small, plain labels in their lines'
  colors, in place of the times beside them, and only when zoomed in.

## 4.10.0

- Each event on the Events page says how long it is and its priority
  ("P1", in the priority's color) at its top right. The length is filled
  in when the event is shorter than it's drawn.
- The line for now is labeled "now", and a dashed line marks the last
  compaction, labeled "last compaction", both at the left edge.
- Swipe left or right to go to the next day or the one before, and pinch
  to zoom in or out around your fingers.

## 4.9.0

- The Events page is a timeline of the day, midnight to midnight, at a
  constant scale. Down its left edge are the times where events start
  and end, then the hours, as many as fit; zoom in or out with the
  buttons at the bottom right. It opens on now, or on another day at its
  first event.
- Beside the times, a band shows the priority of the most important
  event going on, in its priority's color, labeled "P0" to "P3" where it
  starts and stops; it's clear where nothing is.
- Each event shows its summary, then its goals, the primary goal first,
  each after a diamond in the goal's color.
- An event too short for its text is drawn as tall as it needs: the
  strip down its edge is solid for as long as it lasts and dashed below,
  it says how long it is, and a bracket beside the band marks its real
  span. One pushed down by the event before it is joined by a line to
  where it truly starts.

## 4.8.0

- A goal can be measured by follow-through: each of its events that's
  cancelled (pushed off the calendar, or cancelled in a compaction) costs
  points, 25 unless set, and each day with one that happened wins 25
  back. The rating carries over between, so it stays low until days with
  kept events make it up. It starts at 100 30 days back (or however many
  are set), so an older cancellation is forgotten.

## 4.7.0

- Under "Event properties", tapping a goal on the Goals page opens its
  event properties: its priority, fixed time and color, each saying
  whether it's set on the goal or where it comes from, with "Set" or
  "Clear". Priorities 0 to 3 are a tap away, and "…" takes any other;
  clearing one shows what it'll inherit.

## 4.6.0

- A goal can be measured by a time window: whether one of the day's
  events falls between two times, with a grace and a "zero at", as for
  a time of day. A day without any is rated 0. Lunch between 11:30 and
  1:30, say, measuring "Eat well"'s events.
- Any measure can be rated only on days with events of its goal, or of
  another: other days are skipped, without asking its question. "How did
  practice go?" only on days of practice.
- The Goals page no longer says how many sub-goals a collapsed goal has:
  its arrow says it has some.

## 4.5.0

- Goal saves waiting to be sent, and ones that failed, are kept on the
  phone, so they survive the app closing and switching tabs. They're
  sent the same way notes are: ones that failed for want of a connection
  are tried again by themselves, after 5s, 10s, 20s, 40s, then every
  minute, and on Android the background task sends them once the app is
  closed. Ones the server refused wait to be retried. A new goal that may
  have been made before an answer was lost is looked for before it's made
  again.
- A save to a goal that already has one waiting, or that failed, joins
  it, so they're sent as one edit.
- Signing in again on the Goals page retries every save that failed.
- A note or goal that was just saved no longer goes missing from its
  page until the list is fetched again, whether the app saved it or the
  background task did; notes the background task saved used to stay
  missing until the page was refreshed. Each page fetches once after a
  round of saves, rather than after each.

## 4.4.0

- Saving a goal's details, a new goal, or a measure now closes the dialog
  at once, as adding a note does, and saves in the background: the change
  shows straight away, and a goal still being added shows a spinner in
  place of its menu until the server has made it. Saves go to the server
  one at a time, in order, and the goals are fetched once, after the
  last, rather than after each.
- A save that fails isn't lost: the goal stays, with an error in place
  of its menu, offering to try again, edit, or discard it. Tapping it
  opens what wasn't saved, to change and save again.

## 4.3.2

- "Edit measure" (or "Add a measure") now opens the measure editor in
  place of the Measure dialog rather than over it, so closing the editor
  goes straight back to the goals.

## 4.3.1

- A weighted rollup's weights only list active and inactive sub-goals
  (any weight the others had is kept), and grey out inactive ones,
  saying they aren't rated.
- A count's "What's counted" field no longer starts the keyboard
  capitalized, and says it's for display only.

## 4.3.0

- Tapping a goal, or the Overall card, shows its measure: what kind it
  is, what it rates ("10h per 7 days") and its settings, and how it's
  doing by it: its latest rating, its last 8 days, the days gone
  unrated and its recent time. "Edit measure" (or "Add a measure")
  opens the measure editor over it, saying how the measure reads as you
  change it, or what's missing. "Remove" clears it, asking first; its
  past ratings stay.
- A goal's details, where every property can be changed, are now under
  "Details" in its menu, or the Measure dialog's. The menu also has
  "Measure".

## 4.2.0

- The note sheet has - and + buttons beside the time, to move it a
  minute earlier or later, and a Now button to set it to now.

## 4.1.0

- The Goals page's new menu, beside the status filter, picks what each
  goal shows under its name: the time spent on it and its sub-goals in
  the last 24 hours and 7 days, its measure ("10h per 7 days"), its time
  as a share of each window ("37.5% of 24h · 6% of 7d"), or the priority
  and fixed time it gives its events ("Priority 1 · Fixed time"). The
  Overall card follows it too, though its time is shown even when
  there's none. The choice is kept on the device.
- A goal's measure, priority and fixed time are shown only when their
  option is picked, no longer always under its name.
- The time spent no longer has each window's share after it: pick "Time
  as a percentage" for that.

## 4.0.0

- A time-spent, number-of-events or time-of-day measure can look at
  another goal's events as though they were its own goal's: pick
  "Another goal" under "Events of" (with or without its sub-goals'). A
  "work 40 hours a week" sub-goal can measure its parent's events without
  any being tagged with it. This replaces choosing several goals.
- "Time of day" replaces "Wake-up time": when the day's first event of
  the goal starts, or its last ends, by (or not before) a time, with a
  grace and a "zero at". Measure waking from a "get up" goal's events,
  and work's "in by 9:30" and "out by 5:30" the same way. A goal still
  measured by wake-up time needs its measure changed.
- Needs a server with `events_of` and `time_constraint` measures.

## 3.3.0

- On the Goals page, a goal's time in the last 24 hours and 7 days, and
  the Overall card's, is followed by its share of that window when it's
  more than 1/24 (an hour a day): "9h in 24h (37.5%)".
- A goal's time leaves out a window it has no time in, and isn't shown if
  it has none in either. The Overall card's is always shown.

## 3.2.0

- Each goal's time on the Goals page, like the Overall card's, counts only
  the time through goals with the statuses shown: a paused sub-goal's
  time leaves its active parent's when inactive goals are hidden. Time is
  counted by the statuses of the goals events were given, not their
  parents'. Needs a server that splits each goal's time by status.

## 3.1.0

- The Goals page starts with an Overall card: the overall goal, above all
  the others, rated like any goal (by default, the average of the
  top-level goals'), with its last 8 days. It shows the time spent on the
  goals shown in the last 24 hours and 7 days, each event counted once,
  and follows the status filter. Tapping it shows its details, where its
  measure is set; tapping its ratings shows its history. It can't be a
  parent or be given to an event. Needs a server with the overall goal.

## 3.0.0

- Goals are rated once a day, in the daily reflection, and no longer have
  a cadence. A goal without a measure is rated as the average of its
  sub-goals'. Each goal's strike line is its last 8 days' ratings, and it
  says how many days have gone unrated.
- Measures: time spent and number of events count over the last few days
  ("1 visit per 60 days"), and can fall to 0 by a "zero at" number of days
  since the target was last met. Your rating is asked every few days,
  carried over in between. From sub-goals can be their average, a weighted
  average, or a percentile (0 for the lowest, 100 for the highest).
- The Goals page shows the time spent on each goal (and its sub-goals) in
  the last 24 hours and 7 days, up to when notes were last compacted, which
  it notes at the top.
- On the Goals page, tapping a goal's arrow or flag shows or hides its
  sub-goals, and tapping its ratings shows its history. Its menu adds a
  sub-goal, or shows its history or details. Its status is changed in its
  details, by tapping it.
- The Notes page shows when notes were last compacted, and the latest note
  compacted.
- Needs a server whose goals are rated daily (with `get_compaction_status`).

## 2.8.0

- An event that was never given goals, whose goals are inferred from its
  label, shows them "(from its label)" in its details. Opening them and
  keeping them, changed or not, sets them for real. Saving anything else
  leaves them inferred. Needs a server that sends `goals_from_label`.

## 2.7.0

- Press and hold a goal on the Goals page to reorder goals: drag one by
  its handle among the goals it sits with (its sub-goals go with it), then
  tap Done. The order is saved on the server.
- A time-spent or number-of-events measure can count the events of
  chosen goals (a parent included) rather than its own goal's, with or
  without their sub-goals'. The Goals page names the goals it counts.
- Picking a goal's parent lists the goals as a tree, by name, so a
  sub-goal is easy to tell apart; the pick shows its whole path,
  wrapping if it's long. Event goals are listed the same way.

## 2.6.0

- An event in a recurring series links to the series from its details
  ("Repeats: see or change the series"). The series shows its schedule in
  words, its rules, and the properties its events share, and any of them
  can be changed: for all its events, or for that event and the ones
  after it, which starts a new series from there. Needs a server with
  `get_recurrence` and `update_recurrence`.

## 2.5.0

- On the Goals page, a goal's sub-goals start collapsed, and the goal says
  how many it has. Its arrow expands it to show them, and adding a
  sub-goal expands its parent.
- A goal without its own color shows its flag as an outline in the color
  it inherits, rather than a grey outline filled with that color.

## 2.4.0

- A goal's measure, how each period's health is rated, can be edited in
  its dialog. Pick its kind (time spent, number of events, wake-up time,
  your rating, Claude's judgement, or from its sub-goals), then fill in
  that kind's fields, like "10h" per week or "up by 07:00". It's checked
  before saving, as the server checks it.
- The Goals page and a goal's history say what it's measured by, like
  "10h per week" or "1 dinner per week", in place of just its cadence.

## 2.3.0

- Sample data: run with `--dart-define=SAMPLE_DATA=true` (and no
  `MCP_URL`) to try the app with a realistic day of notes, events and
  goals, including every goal status and health ratings.
- Visual tests screenshot the main screens in light and dark. On each pull
  request, CI shows which screens changed, with before, after and
  difference images. See "Visual tests" in the README.

## 2.2.0

- Each active goal with a cadence shows its health on the Goals page: a
  dot in its band's color (green from 70, yellow from 40, red below)
  beside its latest confirmed rating, and a small chart of its last 8
  ratings. A goal with periods gone unassessed says how many, e.g.
  "2 weeks unassessed".
- A goal's menu opens its history: its recent ratings as a bar chart,
  the band edges marked, proposed ratings (not yet confirmed in a
  reflection) hollow, and each assessment listed below with how it was
  reached. Tapping a bar picks it out in the list.

## 2.1.2

- An active goal with no color of its own shows a grey flag outline,
  filled with the color it inherits: its parent's, or as a last resort
  its priority's. A goal with its own color still shows a solid flag in
  it. Goal pickers show inherited colors too.

## 2.1.1

- The Goals page's status filter is a drop-down at the top right, with a
  check box for each status, instead of chips above the list. It stays
  open while you tick several, and a dot on its icon says it's showing
  something other than proposed, active and inactive goals.

## 2.1.0

- Goals have a status: proposed, active, inactive, completed, archived
  or deleted. Each shows its own icon, and anything but active is named
  under the goal. Only active goals take up a calendar label.
- Chips at the top of the Goals page pick which statuses are shown:
  proposed, active and inactive to start with.
- A goal's menu moves it to any other status. Moving an active goal away
  from active, or deleting a goal, asks first.

## 2.0.0

- Goals replace event labels: the **Goals** page replaces the Labels
  page, and needs a server with goals (one without them can't list
  anything there). Goals are listed as a tree, sub-goals indented under
  the goal they're part of, with how many of the calendar's 200 event
  labels are in use.
- Show active, inactive or all goals. Deactivate a goal from its menu
  (after a check) to free its label while keeping its history, or
  activate it again.
- Add a goal with **+**, or a sub-goal from a goal's menu. Tap a goal to
  change its name, parent, color, priority, fixed time, cadence (daily,
  weekly, monthly or every 2 months), target, deadline or note.
- An event's goals are picked by name from the active goals, the first
  one picked being its primary goal; its label now follows its goals,
  so it isn't edited directly any more.

## 1.12.1

- Cancelling an event no longer says it stays in the list, struck
  through: the server doesn't list cancelled events, so it leaves the
  list. A message says it was cancelled.

## 1.12.0

- Each page shows what it showed last time straight away, instead of a
  blank page while it waits for the server. A thin bar across the top
  says it's being refreshed; when the server answers, the page updates
  and the bar goes. If the server can't be reached, the page keeps
  what it has and says it may be out of date.
- On the Events page that's today, the day it opens on; other days
  still load when you step to them.
- The app keeps the server's last answers on the device, where it keeps
  unsaved notes, and forgets them when you sign out.

## 1.11.0

- The Labels page hides labels with no name. They hold the calendar's
  default colors, and aren't meant to be edited.
- A label's name can't be emptied: the dialog says "This can't be empty."
  and keeps it open until you type a name or cancel the edit.

## 1.10.1

- A note waiting to be saved no longer gets stuck showing "Saving…".
  If storing a note's progress on the device fails, or the device storage
  stops answering (after 10 seconds now), the app lets go of the note
  and tries again later, instead of waiting for a restart.
- A note the background task was saving when Android stopped it is
  checked against the server before the app sends it again, so it isn't
  saved twice.

## 1.10.0

- Clearing a label's color or priority now works: the app names them in
  `update_event_label`'s new `clear_fields`, which the server needs to
  blank a value. Before, the server kept the old one.
- A label's name, fixed time and note can be edited and cleared too.
  Fixed time is Yes, No or Not set.
- A label with no color takes its priority's color, and the color editor
  says so.

## 1.9.0

- Edit an event label from its dialog on the Labels page: tap its name,
  color or priority to change it there, then Save. Each changed value
  shows its old value struck through until you save. If saving fails,
  the dialog stays open with your edits and shows the server's error.
- Colors are picked from Google Calendar's 24 calendar colors, from a
  square and hue bar under "More colors", or typed as a hex code. "No
  color" clears it, and emptying the priority clears that; if the server
  won't, the dialog shows its error.
- A label's color shows next to its hex code, and next to each label's
  name when picking an event's label.

## 1.8.0

- Edit an event from its dialog on the Events page: tap a value to
  change it there, then Save. You can change the summary, start, end,
  description, location, label, priority, minimum duration, and whether
  its time and duration are fixed. Each changed value shows its old value
  struck through until you save. If the server moves other events to
  make room, a message says how many. If saving fails, the dialog stays
  open with your edits and shows the server's error.
- Cancel an event from its dialog. The server can't undo this, so the app
  asks first.
- Minimum durations show as "1h 30m" rather than "PT1H30M".
- Picking a label lists the labels by name. As on the Labels page, that
  syncs them from the event label sheet.

## 1.7.0

- A Labels page, from the bar at the bottom of the screen, lists your
  event labels: each one's color, name, priority and whether it's fixed
  time. Tap a label to see all its properties. The server has no
  read-only way to list labels yet, so opening the page syncs them from
  the event label sheet; that applies any edits pending in the sheet.

## 1.6.0

- Tap an event on the Events page to see all its properties, as the
  server has them, in a dialog. Start and end are in local time.

## 1.5.0

- An Events page, from the bar at the bottom of the screen, shows a
  day's events: each one's summary, start and end. Step a day back or
  forward with the arrows, or tap the date to pick one. Notes is still
  the page the app opens on.

## 1.4.1

- The server's name moved from the top of the notes screen into About.

## 1.4.0

- New and edited notes open in a sheet at the bottom of the screen, just
  above the keyboard, with a box four to eight lines tall. Delete is the
  bin at the top of the edit sheet. Swipe the sheet down (or tap above
  it) to cancel.

## 1.3.0

- Shows all uncompacted notes, not just today's, under day headings
  ("Today", "Yesterday", or the date).

## 1.2.0

- Tap a note to edit its description or time, or to delete it (with
  undo). Needs a server with the edit_note and delete_note tools.

## 1.1.1

- The home screen "+" brings the keyboard up on Android 16 too.

## 1.1.0

- The app's version and build number, under About in the menu.

## 1.0.0

Everything up to the start of versioning:

- Today's uncompacted notes from the Time Tracker MCP server, with a "+" to
  add one; signing in with WorkOS; Android, Windows and web.
- Notes not saved yet are kept, shown as pending, and retried until they're
  saved or cancelled, also in the background on Android.
- Notes are sent in the device's time zone.
- A home screen "+" widget and an "Add note" app shortcut, which open the
  New note dialog with the keyboard up.
- The calendar-dial app icon.
