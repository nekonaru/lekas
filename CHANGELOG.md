# Changelog

All notable changes to Lekas. Newest version on top.

## v6.10.0

The Sprint Paper design pass: warm paper surfaces, a teal brand, a ticket hero and smoother motion.

### Improvements

- **New design tokens.** The palette moves to warm paper surfaces, deep teal ink and tangerine accents, with the brand gradient, radii and shadows rebuilt around them.
- **Ticket hero.** Today's opening band is cut like a sprint ticket, with a dashed seam and the open task count as a big tabular number.
- **Floating nav pill.** The bottom bar and the side rail now sit in a rounded paper pill with a soft shadow, and the navigation indicator reads as a pill.
- **Smoother motion.** Entrance, press and tab transitions gain a scale settle, presses use the spring curve, and the FAB and nav indicator read as pills.
- **Refreshed logo.** The launcher icon, the adaptive background and the in app logo use the new teal gradient.

## v6.9.0

The finishing pass: contrast on gradient surfaces, one drawer row component, and every text field on the v6 input theme.

### Improvements

- **Gradient surfaces.** The small pills on gradient bands use dark glass, so their text keeps AA contrast on the warm end.
- **One drawer row.** The glyph and the count bubble of the drawer are shared widgets, so every row, live badges included, stays identical.
- **Capacity bar.** Today's daily budget is a bordered card with a rounded meter and a tabular counter.
- **Settings sections.** Section headers and grouped cards follow the same band and hairline as Today.
- **Inputs.** Every text field drops its old square outline and follows the filled, rounded v6 input theme, 57 fields across 27 files.
- **Intro contrast.** The splash tagline is brighter and heavier.

## v6.8.0

The third design pass: the Categories, Semester and Calendar tabs, plus one shared gradient action button.

### Improvements

- **Category rows.** Each category shows its own gradient identity tile with the initial, and a bolder name.
- **Semester hero.** The active semester band uses the aurora gradient with the hero radius and a floating shadow.
- **Calendar.** Today is a filled cell, the selection an outline, and the jump-to-today action carries the brand gradient.
- **One action button.** Every primary floating action in the app now comes from one gradient component, so Today, Categories, Calendar and Task Detail match.

## v6.7.0

The polish pass: onboarding, task detail, the lock gate and the command palette join the v6 design language.

### Improvements

- **Onboarding.** The first run opens on an aurora brand card with the mark and name, choice buttons that answer with a spring, and a gradient start button.
- **Task detail.** The header is a tinted identity panel with colour coded badges and fact rows, and the done button carries the brand gradient.
- **One brand header.** The drawer and Settings now share a single header component, so the two surfaces stay identical.
- **Command palette.** Results sit in tinted squircles beside a search field that matches the sheets around it.
- **Lock gate.** The unlock screen is a gradient backdrop with a solid card, so every label keeps its contrast, and the cover before it matches the brand.

## v6.6.0

The look and feel release: a fresh design language across the app, a new Today header and smoother motion.

### Improvements

- **New design language.** A warmer aurora palette, rounder surfaces, a sharper type ramp and soft shadows now run through every screen in light and dark mode.
- **Today opens with a hero.** A time aware greeting, the full date and the open workload sit on one gradient band above the list.
- **Cards that read faster.** Task rows carry a tinted priority mark, a colour coded urgency capsule and an overdue subtitle in red.
- **Smoother shell.** The tab switch is a fade and settle, the navigation bar rests on a rounded sheet, and the drawer opens with the aurora brand band.
- **Quick Add.** The sheet has its own header and a full width gradient save button.
- **Livelier intro.** The launch reveal paints the aurora gradient with a filling progress hairline.

## v6.5.1

The perfection pass: two independent audits of the newest code, and every confirmed finding fixed.

### Improvements

- **Backups are safer by default.** The app lock hash never leaves the device, an encrypted file is size checked before it is read, the automatic backup only records success after the copy lands and no longer leaves a second full export behind, and the folder picker uses Android SAF so the copy is actually writable.
- **Search matches the same rule on both paths.** The FTS index and its LIKE fallback both require every token, LIKE wildcards are escaped, and the index is retried on open if a build lacked FTS5.

### Bug fixes

- **Restoring data.** A duplicate journal entry for one day can no longer lock that day, same-name tags are remapped on merge, and the lock keys are never imported.
- **Typed cards.** After checking an answer, Hard and Easy are enabled too, not only Forgot.
- **Quick add from the shortcut or tile while running.** The sheet is no longer opened and closed in the same frame.
- **Unknown links** no longer push a second shell.
- **What's new.** A fresh install seeds its version at the end of setup, so the screen can appear on a later upgrade.
- **Focus timer.** The header fits a 360dp phone, a length changed mid-run applies when the phase ends, the ongoing notice says "break" during a break and is cleared on launch (it cannot be dismissed by hand), and its id can no longer collide with a reminder.
- **Journal.** A late load cannot overwrite the day or mood you picked.
- **Day timeline.** A failed move is reported, and the row is read fresh before it is written.
- **Accent reset.** Choosing Default clears the custom accent again.
- **ICS import.** Today's occurrence is no longer dropped, BYDAY is truly optional, a rule that expands to nothing keeps its event, and a failed import cannot leave the screen busy forever.
- **Crash log.** Appends are serialized and a truncated entry never splits a character.
- **Exam coverage** is counted per exam instead of one number for every card.
- **Integrity check** covers every declared relation and reports a failed query instead of calling it clean.
- **Study package** is one consistent snapshot and leaves trashed items and their subtasks out.

## v6.5.0

The data-in release: a Markdown checklist imports back as tasks, a CSV without a title column asks which column it is, and the last save buttons are guarded.

### New features

- **Markdown import.** A checklist (- [ ] task) from any notes app becomes inbox tasks, done ones included, in one batch.

### Improvements

- **CSV title mapping.** A CSV without a title header asks which column holds the title instead of refusing the file.

### Bug fixes

- **Double taps.** The subtask dialog, the score dialog and duplicate merge can no longer run twice.

## v6.4.0

A small release: global search now reads the SQL full text index, and a few remaining per-frame queries and merge edge cases are fixed.

### New features

- **Indexed global search.** Task search runs against the FTS5 index (with a LIKE fallback) behind a 200 ms debounce, so it stays fast with thousands of tasks.

### Improvements

- **Cached reads.** The deadline history and smart snooze screens read their task once instead of on every rebuild.
- **Merge keeps tags.** Merging a backup that has a same-name tag links the imported tasks to the local tag instead of orphaning them.

### Bug fixes

- **What's new.** The version is marked seen only after the screen was shown, so a failed push is retried instead of lost.

## v6.3.1

The bug-hunt release: upgrades from very old databases, backup compatibility and device-lock safety, plus a set of async and state fixes from a full audit.

### Improvements

- **Real old-database tests.** The migration fixtures now recreate schema 2 and schema 6 honestly (no later table or column), and the upgrade path was corrected to match: an index is no longer created on a table the file never had, and columns added after a table's own creation are no longer skipped.

### Bug fixes

- **Restoring an old backup.** Columns added since the file was written get their defaults instead of rejecting the whole import, and journal entries now travel with the backup.
- **App lock after a restore.** Lock settings stay on the device, so a backup from another phone cannot enable a lock with a PIN you do not know.
- **Merging a backup.** Local rows are kept instead of overwritten, and the import no longer leaves two active semesters that made the semester screen throw.
- **Deleting a course.** Its scores and simulations go with it, and its cards move to the general deck instead of showing up as a "?" deck.
- **Class promotion.** The new semester's courses no longer start with last year's final grade.
- **Repeat controls.** Skip and complete both keep the start date in step with the deadline.
- **Calendar import.** Weekly rules keep the phase and the count of the original series.
- **Windows line endings.** A note written with CRLF exports and re-imports without losing text.
- **Focus and review sessions.** A failed write no longer freezes the review or the exam planner, and the timer is keyed by task so a session is never saved against the wrong one.
- **Quick add and share intake.** Repositories are captured before writes, so dismissing the sheet mid-save cannot drop its tags or subtasks, and quick add writes the task and its extras in one transaction.
- **Settings and widget sync.** The lock gate covers the app until its state is read, a widget payload is only marked written after the platform call succeeds, and the daily update check retries after a network failure.

## v6.3.0

A focused release: decks travel between phones as one document, and the calendar uses the width of a tablet.

### New features

- **Deck sharing.** Export a whole deck as a JSON document (card content, types, options and tags) and import it into any deck.
- **Settings search.** A search field filters every setting entry by its label and runs the same action.
- **First-run tip.** A one-time card on Today explains the swipe and long-press gestures.
- **Two-pane calendar.** On tablets and wide windows the month grid and the day agenda sit side by side instead of stacked.

## v6.2.0

The planning and wellbeing release: full text search, a journal with a wind-down reminder, archived semesters, habit schedules, selective promotion, automatic backups, Markdown export, integrity and crash logs, high contrast, auto cloze, spread exam plans and time blocking.

### New features

- **Full text search.** A SQLite FTS5 index over task titles and notes, with a plain LIKE fallback when the engine lacks FTS5.
- **Journal and wind-down.** One mood and note entry per day with a history list, plus an optional evening reminder to stop and sleep.
- **Semester archive.** Hide a semester from the active list without deleting anything, and restore it later.
- **Habit schedules and targets.** Weekdays and a weekly target per habit, editable from the card; off days keep the streak alive.
- **Selective promotion.** Choose exactly which courses a class promotion copies into the new semester.
- **Automatic backups.** Pick a folder once and a dated copy is written there at most once a day, keeping the newest five.
- **Encrypted backups.** A password protected backup (PBKDF2 with AES-GCM) that is safe in a cloud folder and restores with the same password.
- **Markdown export.** Share tasks and cards as a readable document.
- **Integrity check and crash log.** System Health can verify the database and orphans, and shows the local crash log.
- **High contrast theme.** Stronger ink and edges on top of either theme.
- **Grade CSV import.** Scores load from a CSV with label and value columns, the same header the export writes, in one batch.
- **Auto cloze.** Build a cloze card from a sentence by choosing the word to hide.
- **Spread exam plans.** Review days are distributed evenly to the exam, with no duplicate plan on a second tap.
- **Simulation trend.** A small bar chart of the last runs on the result screen.
- **Time blocking.** An hour grid on the day screen: long-press a task chip and drop it on another hour, with undo.

### Improvements

- **Schema 17** adds the full text index, the journal, semester archiving and habit schedules, with a migration from every older version.

## v6.1.0

The learning and planning release: typed answer cards, a cumulative GPA, a needed-grade projection, merging duplicates and a command palette.

### New features

- **Typed answer cards.** A card type where you type the answer; case, extra spaces and a trailing period are forgiven before the expected answer is shown.
- **Cumulative GPA.** The transcript shows the SKS weighted IPK across every semester, not only the active one.
- **Needed grade.** The grade book projects the score still needed on the ungraded components to reach a target average, and says when it is out of reach or already secured.
- **Merge duplicates.** A task with twins can absorb them: notes, subtasks, tags, files and dependencies move to the survivor and the rest go to the trash, where they can be restored.
- **Command palette.** A search field in the app bar over every screen and action; tab entries switch the shell tab, the rest open as pages.

## v6.0.0

The v6 foundation release: a responsive shell, restored state, device unlock, a live timer notice, start dates, repeat skipping, card retention, exam topics and an AMOLED theme.

### New features

- **Responsive shell.** A side navigation rail on tablets, foldables and wide windows, the bottom bar on phones.
- **Restored state.** After Android closes the app in the background it reopens on the tab you left.
- **What's new.** One short screen per update, shown only after an upgrade.
- **Ongoing focus timer.** A silent, non dismissible notification keeps the remaining time visible while the timer runs.
- **Quick Settings tile.** Quick add opens straight from the notification shade.
- **Device unlock.** The lock screen can use the phone's own biometric or screen lock, with the PIN as the fallback.
- **Start dates.** A task with a future start date waits off Today while the task list still shows it.
- **Skip a repeat.** Move a repeating task to its next occurrence without completing it.
- **Attachment previews.** Image attachments show a thumbnail.
- **Card retention.** Every review is logged and Study Stats shows the 30 day recall percentage.
- **Exam topics.** A per exam checklist of chapters that feeds the coverage meter.
- **AMOLED black.** Pure black dark surfaces for OLED screens.
- **Daily capacity.** A bar on Today adds up the open task estimates against an editable daily minute budget and warns when the day is over budget.

### Improvements

- **Schema 16** adds the review log and exam topics, with a migration from every older version.
- **Native polish.** Predictive back, a branded launch screen, a monochrome notification icon, per-app language, app shortcuts and a device credential prompt.

### Bug fixes

- **Overflow on a 360dp phone.** The semester hero and the task filter chips no longer overflow on a narrow screen.

## v5.3.0

A shorter first run and a live subtask editor, with the morning summary reduced to one pass over the task list.

### New features

- **One-step setup.** The first run asks only for language and level. The first course and habit are created from the app's own empty states, so nothing is forced in a wizard.
- **Live subtasks.** The subtask screen streams its rows, the add button asks for a title, and a drag writes the new order in one batch.

### Improvements

- **Morning summary in one pass.** Today, overdue and tomorrow are bucketed in a single loop instead of four filters over every task.

### Bug fixes

- **Dead add button on subtasks.** It read a text field that was not on screen; it now opens a title dialog.

## v5.2.0

The second polish release: the parser and Today stop rebuilding work on every keystroke, widgets redraw only what changed, and failed writes are reported instead of ignored.

### Improvements

- **Parser reuse.** Quick Add merges its dictionaries and compiles its word patterns once, not on every keystroke.
- **Today derives once.** Grouping, scoring and sorting are reused while the task list, the waiting set and the minute stay the same, so a selection tap no longer redoes them.
- **Widgets redraw only what changed.** A task edit used to rewrite and redraw all five widgets; now only the affected payload is written.
- **Leaner lists.** The shared entrance animation stops after the first rows so recycled rows never re-animate, and the share intake list builds its candidates lazily.
- **Missed writes surface.** Restoring a task, deleting a dependency, removing a focus task, saving attendance settings and activating a semester now report a failure instead of dropping it.

### Bug fixes

- **Focus timer save failure.** A failed session write is logged and shown, never an unhandled error, and the timer still moves on.
- **Undo banner after teardown.** The five second timer no longer calls into a disposed messenger.

## v5.1.0

The audit and polish release: reminders follow the phone's own time zone, the focus timer survives the background, back behaves natively, and dozens of per-row database reads are batched.

### New features

- **System health.** A read-only screen shows the schema version, index count, backup age, notification and exact alarm state, and any route waiting from a notification.
- **Focus timer that survives.** Remaining time is derived from the clock instead of counted ticks, a phase is restored after the app is killed, and the timer keeps the right time in the background.
- **Native back.** Android predictive back, back returns to Today before leaving the app, back is blocked while the lock or intro covers the app, and leaving a review mid-way asks first.
- **Instant deep links.** A launch that already has a target skips the brand intro, and app shortcuts open quick add, Today or cards both cold and warm.
- **Fade-through tabs.** Tab switches use the Material 3 fade and settle motion.

### Improvements

- **Batched database work.** Removed N+1 reads in dependencies, attendance, report card, habits, quick add, share intake, batch edit, global search and spaces; counts now come from SQL; CSV import, backup restore, reminder reconcile and permanent delete write in batches.
- **Cached futures.** Task detail, class schedule, space detail and search keep their reads in fields instead of restarting them on every rebuild.
- **Native polish.** The launch screen matches the brand, the notification small icon is monochrome, widgets stop waking every 30 minutes, and system bar icons follow the theme.
- **Safer async.** Mounted checks around awaits, controllers disposed on every path, and failed writes reported instead of discarded.

### Bug fixes

- **Wrong reminder times outside WIB.** The time zone was requested from a channel that never existed, so every device fell back to Asia/Jakarta.
- **Weight component save.** Saving twice threw on the primary key and left duplicate rows; it now loads existing weights and replaces them in one transaction.
- **Folder picker hang.** A picker still open when the activity is recreated no longer leaves its future pending.

## v5.0.0

The design, motion, performance, system and native release: one token system, shared animation, faster lists, offline diagnostics, and deeper Android integration, all still offline.

### New features

- **Design system v5.** Three layer tokens (primitive, semantic, component): type scale, radius and elevation scales, semantic status colours, one shared page transition, and a WCAG AA contrast check that proves both themes stay readable.
- **Unified motion.** One curve and duration set across every screen, staggered list entrances on cards, animated progress ring and bar, check-off and flip micro-interactions, finite skeleton loading, always reduced motion safe and testable.
- **Performance.** Backup and calendar work run off the UI thread in an isolate, lists are windowed, streams and queries are cached, schema 15 adds a simulation-history index, images are memory bounded with cleanup, startup is deferred past the first frame, widget work pauses in the background.
- **System health.** A read-only screen shows schema version, index count, backup age, notification and alarm state, and pending route; typed failures replace bare `catch (_)`; versioned settings resolve defaults in one place; restorable undo is uniform.
- **Accessibility.** 48dp targets everywhere, screen reader labels on icon-only actions and progress, semantics on custom widgets, a 2x text-scale test, reduced motion honoured app wide, status never colour alone.
- **Native Android.** App shortcuts (quick add, today, cards), `lekas://` deep links including task, Android 13 per-app language (Indonesian default), R8 shrink and resource shrinking with safe keep rules, correct receiver exports.
- **Undo everywhere.** Undo now restores removed cards, habits and class slots as well as mass edits.

### Improvements

- **Schema 15** adds a simulation-history index with a safe upgrade path from any older version.

## v4.0.0

The big workflow release: energy-aware Today, deeper planning, richer flashcards, and school, college and data tools, all offline.

### New features

- **Task energy levels.** Tasks carry a light, medium or heavy level and Today suggests a task that fits the time of day; exams get an early H-7 reminder.
- **Calendar drag and schedule conflicts.** Drag an agenda task onto another day with undo, and overlapping classes with another course are flagged in the schedule.
- **Template placeholders.** Applying a template asks for a date and fills title, date, time, category and weekday placeholders in its title and subtasks.
- **Exam coverage.** The exam screen shows a coverage meter of finished study topics and reviewed cards.
- **Card tags and image cards.** Tag cards with comma separated labels, filter a deck by forgotten, not mastered or ready, and attach a local image copied into app storage.
- **Mastery report.** Study Stats groups cards into mastered, learning and needs review and recommends the next session.
- **Simulation history.** Every finished exam simulation is saved so scores can be compared over time.
- **Class promotion and GPA target.** Copy the course structure into a new semester without losing old grades, and track an SKS-weighted 4.0 GPA against a target.
- **Undo and study export.** Mass edits restore every touched task and tag in one tap, and a study package JSON can be shared safely.
- **Full weekly .ics import.** Supported weekly rules expand into individual dated tasks, and accessibility improves with labelled icon buttons, 48dp targets and reduced motion support.

### Improvements

- **Schemas 13 and 14** add task energy, card tags and images, and simulation history, with migration coverage.

## v3.0.0

The full study workspace release: bulk editing, deep links, five widgets, a weekly plan and a transcript across semesters.

### New features

- **Edit many tasks at once.** Move, reprioritize, change status or add tags to a selected set of tasks in one pass.
- **Task deep links.** `lekas://task/<id>` opens a task directly from a link.
- **Flashcards 3.0.** Ordering and matching-pair cards, plus an exam simulation built from multiple-choice cards.
- **Transcript and weekly plan.** Every semester's numeric average in one view, and a seven-day plan with deadlines beside weekly classes.
- **Onboarding with a first habit.** Setup ends with an optional habit created alongside the first space.
- **Fifth home widget.** A compact widget shows how many flashcards are due.

### Improvements

- **Schemas 11 and 12** add repeat weekdays and explicit card order, with migration and index coverage.

## v2.3.0

The workspace now covers setup, a full transcript and a week at a glance.

### New features

- **Onboarding with a first habit.** Setup ends with an optional habit, created together with the first space in one pass.
- **Transcript across semesters.** One screen shows every semester's numeric average and the overall mean, skipping semesters without grades.
- **Weekly plan.** Seven days show tasks due that day beside the weekly class slots, with previous and next week navigation.

## v2.2.0

A larger step toward a full study workspace: bulk edits, deep links and two new card types.

### New features

- **Edit many tasks at once.** Pick tasks, then move them to a category, change priority or status, or add tags in one pass.
- **Task deep links.** `lekas://task/<id>` opens a task directly from a link, notification or share sheet.
- **Ordering and matching cards.** Flashcards can hold ordered steps and `prompt|answer` pairs, with an exam simulation built from multiple-choice cards.

### Improvements

- **Schema 12** stores an explicit order for cards; the migration and index tests are updated.

## v2.1.1

A native-correctness and smoothness patch found by a fourth deep audit.

### Bug fixes

- **Reminders keep their own ids.** The task-unblock notice no longer shares an id with the daily habit alarm, and background snoozes set the local timezone before scheduling, so they fire at the intended local time.
- **Widgets really follow changes.** The sync provider now subscribes to class slot, exception, space and semester streams instead of discarding them, so timetable and subject edits redraw the widgets.
- **No duplicate writes.** Rapid taps during flashcard review and exam-plan creation are guarded, and attachment ids are unique UUIDs.
- **Fewer rebuild reads.** Exam, attachment and report screens keep their futures in state instead of querying on every rebuild.

### Improvements

- **Timer settings while running** take effect on the next reset instead of desyncing the progress bar.

## v2.1.0

A design and motion pass across the app, with accessibility fixes and no data changes.

### New features

- **Shared 3D flip card.** Flashcards now turn on the Y axis with the app's motion curve, including an instant mode when the system asks for reduced motion.
- **One progress ring.** Report cards and GPA projection use the same circular progress component with a percent label.

### Improvements

- **Reduced motion everywhere.** The shared entrance and press animations return their child unchanged when animations are disabled.
- **Staggered habit list.** Habit cards arrive one after another with capped delays, so long lists still settle quickly.
- **Accessibility.** Remaining icon-only buttons gained tooltips on calendar, category, task and subtask screens.

## v2.0.0

The big study update: focus, flashcards and grades all gain a second dimension, and repeating tasks and exam prep become smarter.

### New features

- **Focus sessions with adjustable rhythm.** Work and break minutes are persisted, with presets, automatic breaks and a day-grouped session log showing task titles and total minutes.
- **Three flashcard types.** Question-answer, fill-in-the-blank with `____`, and multiple choice, carried through the editor, review screen and CSV round trip.
- **College grade book and GPA projection.** Courses carry a numeric final grade, open the grade book and contribute to a semester GPA projection, while SMA keeps its KKM report card.
- **Weekday repeats.** Repeating tasks can name specific weekdays, created from a weekday picker with localized day names.
- **Exam study plans.** One tap on an exam creates review tasks seven, three and one days before the deadline, skipping dates that already passed.

### Improvements

- **Schemas 10 and 11** add card types and repeat weekdays with automatic migration, index and migration coverage.

## v1.34.0

A larger update: focus sessions become a real routine, flashcards gain two new types, and college gets the grade tools that were school-only.

### New features

- **Pomodoro 2.0.** Focus and break minutes are editable and saved, with quick presets, an automatic break and a session log grouped by day with task titles and total minutes.
- **Flashcards 2.0.** Cards can be question-answer, fill-in-the-blank (`____`) or multiple choice, and the CSV round trip carries the new type and options.
- **College grade book and GPA projection.** Courses can carry a numeric final grade, open the grade book, and the semester hero leads to a projected GPA, while school keeps its KKM report card.

### Improvements

- **Schema 10.** Card type and options are migrated automatically, with index and migration tests updated.

## v1.33.0

A performance pass on the screens you open most, without changing what they do.

### Improvements

- **Cached badge stream.** The flashcard due-count stream is shared across tab switches instead of reopening a table watch on every tab change.
- **Fewer repeated queries.** Habit checks load in one query instead of one per habit in Study Stats and Daily Review; the Kategori inbox row reuses its parent's task stream; the Semester tab groups tasks once instead of scanning them per subject.
- **Cheaper habit grid.** Each habit card reads the clock once instead of three times per day cell.

## v1.32.0

Flashcards now remind you to keep the review habit going.

### New features

- **Daily flashcard reminder.** The Flashcards screen has an optional daily nudge with a chosen time on its own notification channel. Enabling asks for permission only when needed; disabling cancels the alarm, and both settings persist.

## v1.31.0

Missing a habit no longer has to break your streak.

### New features

- **Protected rest days.** Long press a habit day to mark it as rest: the streak continues, but the day does not count as a check-in. A tap clears it in one step, and rest days are distinct from real check-ins in the history.

### Improvements

- **Schema 9.** Habit check rows now carry a kind; migration from older releases happens automatically and backups carry the new field.

## v1.30.0

The SMA report card now carries attendance next to grades, like a real rapor.

### New features

- **Attendance on the report card.** Every subject row shows attended and planned meetings from the attendance records, and the shared text recap includes the same numbers.

## v1.29.0

A streak that counts all your study, and a proper pause after every focus session.

### New features

- **Study streak.** The streak in Study Stats now counts a day when you finished a task, ran a focus session or checked a habit, not only completed tasks.
- **Break after focus.** Finishing a focus timer records the session and starts a five minute break automatically. The break can be skipped and never writes a focus session.

## v1.28.0

A quiet end-of-day recap and an honest look at how long work actually takes.

### New features

- **Daily review.** A drawer entry shows today's finished tasks, open overdue work, focus minutes and habits checked, with one tap to share the recap as text.
- **Estimate accuracy.** Study Stats compares estimated minutes with focus minutes actually recorded for those tasks, only when both exist, and shows how far over or under the estimate you landed.

## v1.27.0

Finding anything in a growing Lekas database now takes one search box.

### New features

- **Search everything.** A new drawer entry searches tasks, flashcards, habits and subjects together with token matching, grouped results and one tap to the owning screen. Typing reads one in-memory snapshot, so the database is never queried per keystroke.

## v1.26.0

Study Stats now lets you set the weekly promises you actually want to keep.

### New features

- **Editable weekly goals.** The screen shows progress toward a task-completion target and a focus-minute target, both measured from data you already have. Tap Edit to change either number; zero turns a goal off.

## v1.25.0

The habit tracker can now remind you once a day, on your own schedule.

### New features

- **Daily habit check-in reminder.** A switch and a time button on the Kebiasaan screen book one repeating daily notification on its own channel. The time is saved in settings, disabling the switch cancels the alarm, and notification permission is requested only when the reminder is turned on.

## v1.24.0

A second deep audit hardens parsing, saving and widget refresh, and flashcard decks now travel as CSV files.

### New features

- **Flashcard decks as CSV.** Each deck can share its front/back pairs as a CSV file or import cards from one, with a preview and a 500 card cap.

### Bug fixes

- **Impossible dates are honest.** "31 februari" and "tanggal 31" clamp to the last day of the month and ask for confirmation instead of rolling into the next month; short space codes no longer eat letters of ordinary words, and priority conflicts no longer depend on word order.
- **Failed saves are recoverable.** Quick Add and Share Intake now report a failed write and stay usable; share rows already written are unchecked so a retry cannot duplicate them.
- **Fresh data everywhere.** Task Detail reloads after an edit, home widgets redraw after class, space, semester or language changes, onboarding cannot double-insert its first space, and attachments are copied into app-owned storage before being linked.

## v1.23.0

A deep audit tightens the recurring, reminder and navigation flows, and the habit tracker gets a 90-day history.

### New features

- **Habit history grid.** The Kebiasaan screen shows a 90-day heatmap of daily check-ins, using the same component and visual language as Study Stats.

### Bug fixes

- **Recurring tasks complete once.** An atomic `markDone` stops rapid taps from duplicating the next occurrence, and a monthly repeat on Jan 31 now lands on Feb 28 instead of rolling into March.
- **Reminders no longer ring for finished tasks.** Future snoozes retire when a task is finished or deleted, permanently deleting a task cancels its alarms, and a class hold landing inside quiet hours waits until 06:05 instead of ringing in class or past 22:00.
- **No stale warnings.** Today derives its inbox count from the live task stream, refreshes notification permission on resume, and drawer tiles close the drawer exactly once.

### Improvements

- **The activity heatmap is shared.** Study Stats and the habit tracker use one component, and the aligned first week no longer loses its earliest days.

## v1.22.0

The app gets calmer and more consistent, and studying slips into the daily flow.

### New features

- **Flashcards on Today.** A dismissible banner on Today opens the deck whenever cards are due.
- **Week-over-week scorecard.** Study Stats compares this week against last week with colored deltas for focus minutes and tasks completed.

### Improvements

- **One empty state, everywhere.** Every screen now uses the shared animated empty state, so all empty screens read the same.
- **Small a11y wins.** Icon-only buttons across the newer screens gained tooltips.

## v1.21.0

Tasks now travel to and from spreadsheets, right next to the calendar bridge.

### New features

- **Spreadsheet (.csv) export.** The drawer's Data section gains a Spreadsheet screen: every task exports as a row with title, type, deadline, priority, status, space, weight and tags, ready for any spreadsheet app.
- **Spreadsheet (.csv) import.** The same screen imports a CSV with a title column: tags split by semicolons are created on the fly, rows without a title are skipped, and the import is capped at 1000 rows with a preview before anything is written.

### Improvements

- **The CSV round trip is strict.** Quoting, doubled quotes, a BOM and commas inside cells all behave, and CRLF or LF both parse.

## v1.20.0

Lekas understands a few more ways to say when, and shows where your study time goes.

### New features

- **Parser learns next-period phrases.** "bulan depan" and "next month" land on the same day next month (clamped on short months), "akhir bulan" and "end of month" land on the last day of this month, "akhir bulan depan" and "end of next month" land on the last day of next month, and "tahun depan" and "next year" land on the same date next year (Feb 29 becomes Feb 28). The relative phrases ask for confirmation.
- **Focus per subject.** Study Stats now lists the top five subjects by focus minutes from the last 14 days, with a bar proportional to the leader.

### Bug fixes

- **Habits tap the right day.** Tapping any circle in the 7-day grid used to toggle today; it now toggles the day under the finger, so missed days can be checked in later.

## v1.19.0

Lekas helps you keep the small promises too: a habit tracker with streaks, a 90-day activity map, and CSV export for your grades.

### New features

- **Habit tracker (Kebiasaan).** Check-off habits with a 7-day grid and a streak counter that forgives a today without a check yet; the drawer's Study section carries the entry, and the weekly total shows how many of the promised check-ins you kept.
- **90-day activity heatmap.** Study Stats now shows a GitHub-style grid of every day a task was completed, with a less-to-more legend.
- **CSV export for grades.** The grade book shares a subject's score log as a CSV file (BOM and quoting included), ready for spreadsheets.

### Improvements

- **Schema 8.** Habits and habit check-offs join the database with their own index; upgrading from any older release happens automatically, and backups export and import both tables.

## v1.18.0

Lekas learns to speak calendar: export classes and deadlines to a .ics file any calendar app can read, and import a calendar back as tasks.

### New features

- **Calendar (.ics) export.** The drawer's Data section gains a Calendar (.ics) screen: every open task becomes an all-day event and every weekly class becomes a recurring event, shared as a file any calendar app can read.
- **Calendar (.ics) import.** The same screen imports a .ics file into Lekas: every event becomes an inbox task, previewed before anything is written, capped at 500 events per file.
- **Live due badge.** The Flashcards drawer row shows a live badge with the number of cards due today.

### Improvements

- **The importer is strict.** Malformed files are rejected with a clear message and imported titles are capped, so a hostile file cannot flood the inbox.

## v1.17.0

Lekas grows a full grade story for SMA students while college mode stays exactly as it was.

### New features

- **Buku Nilai (SMA).** School subjects carry a grade book: add scores (label like Harian 1 or UTS, 0-100, date, note), see the live average with a green or red KKM verdict, and set the KKM you want, all from the subject page. Weights from the grade components apply when they exist. College mode is untouched.
- **Report Card (Rapor).** School mode adds a Report Card entry on the Semester tab: every subject of the active semester with its average and KKM verdict, the semester average on the brand card, and one tap to share the whole report as text.
- **Smarter school demo.** The school sample data now seeds three sample scores, so the grade book and the report card are populated on first launch.

### Improvements

- **Schema 7.** The database gains the scores table with a per subject index; upgrading from any older release happens automatically.
- **Backups cover the grade book.** Export and import carry the scores too.

## v1.16.0

Lekas becomes a study companion too, with spaced-repetition flashcards and focus sessions you can actually measure.

### New features

- **Study flashcards.** A new Flashcards entry in the drawer's Study section shows a general deck plus one deck per subject, with every card on its own SM-2 schedule: tap to flip, grade Again, Hard or Easy, and the card comes back right when you should review it.
- **A real focus timer.** The focus mode on Today now runs a 15, 25 or 45 minute timer that records every session (the table existed, but nothing wrote to it).
- **Study Stats.** A new screen shows focus minutes today and this week, the day streak of completed tasks, a 14-day bar chart, and your flashcard totals.

### Improvements

- **Backups cover flashcards.** Export and import now carry the study cards, so switching phones keeps your review progress.
- **Schema 6.** The database gains the flashcards table with an index on the due date; upgrading from any older release happens automatically.

## v1.15.0

Lekas gets a rebuilt Settings screen and a deeper SMA mode in this update.

### New features

- **Rebuilt Settings screen.** Settings opens with a brand header (the mark, the tagline and a version chip) and every section lives in its own rounded card with tinted icons: Appearance, Reminders, Backup, Tools, Shortcuts, School, Sponsors and About.
- **Deeper SMA mode.** School subjects now carry a Kelas (10, 11 or 12) picked right in the space form, shown on the subject page, and every course label flips to subject wording (Manage Subjects, Subjects This Semester) when the app is set to SMA.
- **School-aware sample data.** The demo data creates a Matematika subject with school-flavored tasks for SMA accounts.

### Improvements

- **Localized theme picker.** The theme dialog shows Match system, Dark or Light in the app language instead of the raw enum names.
- **Sponsor links in one card.** The sponsor rows sit inside the same card style as every other section, scannable at a glance.

## v1.14.0

Lekas ships working versions of its recurring tasks, saved search views and quick links, honest exports and a faster list rebuild, plus a round of audit fixes.

### New features

- **Recurring tasks that repeat.** Simple recurring tasks (daily, weekly, monthly) now create the next occurrence automatically when you check one off in Today; each new occurrence keeps the same rhythm.
- **Saved search views that actually work.** Search & Filter now has a bookmark action to save the current query, category, type, tag, status and sort; the Saved Views screen lists them and reopens the exact filtered search.
- **Quick links you manage.** The drawer's quick links entry now shows your own links (add with the + button, open in the browser, delete) instead of three hardcoded fake campus hosts.

### Improvements

- **Faster lists.** Spaces, semesters, class slots, space items and quick links now return one watch stream per query instead of a new one per rebuild, so visible screens stop resubscribing on every tap.
- **Today stays actionable.** Completed tasks leave Today entirely; they live in the task list and the completed log, not next to the open workload.
- **Morning and night summary, now useful.** The screen lists today's and tomorrow's tasks and overdue work with one tap check-off and a tap into each task's detail page.

### Bug fixes

- **Five screens crashed or froze on dialog close.** Missing mounted checks in the file import, share capture, class schedule time picker, task form date/time pickers and meeting notes are all guarded now.
- **Exports tell the truth.** The "Export Image and PDF" menu is now "Share Reports" (text, via the share sheet) and every subtitle names what it actually produces.
- **Dead menus removed or made real.** The "Automatic Backup", "Icon Shortcuts" and "Advanced Widgets" tiles that did nothing are gone or folded into real Tools and Shortcuts sections in Settings; unreferenced OCR, multi-line quick add and encrypted backup screens are deleted.

## v1.13.0

Lekas opens with a brand reveal, packs deeper category and course management, and brings a sponsor section to Settings, all with a calmer drawer and menus.

### New features

- **Intro reveal.** The app now opens with the Lekas mark, wordmark and tagline fading in over a brand gradient, then dissolves into the app.
- **Sponsor and about in Settings.** A support section with GitHub Sponsors, Saweria, SociaBuzz and BagiBagi, plus an About dialog and the source link, all opening via the platform channel (https only).
- **Deeper course and category management.** The space form now edits name, color, code, SKS and target grade; the Semester screen's course rows offer edit, archive and delete inline; Kategori and Courses show live open-task counts per row.

### Improvements

- **Calmer drawer.** The menu groups tasks, data and system under labeled sections with tinted icons, a brand header with the live version chip, and a trash badge that counts what can still come back.
- **Smoother empty states.** Empty screens fade and scale in with a soft glow instead of popping in.

### Bug fixes

- **Intro no longer swallows taps.** The splash removes itself after its reveal, so onboarding and the lock gate beneath it receive the first taps as expected.

## v1.12.0

Lekas swaps the Inbox tab for a Categories tab, makes the calendar a working agenda, stores course files on your phone, and manages attendance and the bring list per course.

### New features

- **Categories tab.** The Inbox tab is gone; in its place sits Kategori, free-form containers named however you want (organizations, committees, communities), plus an uncategorized row at the top of the list for tasks without a category.
- **Files per course.** Each course keeps modules, notes, papers, archives and folders inside a real tree on your phone storage. Pick the folder once; every course gets a Lekas folder with its own subfolders; no file ever leaves the phone.
- **Semester tab carries Mata Kuliah.** Manage the courses of the active semester from the Semester tab; free containers live under Kategori.
- **The calendar is a real agenda.** Class times and tasks for the selected day are listed under the month grid; tap any entry or any day cell, see all tasks of a busy day, check tasks off, or dive into a course.
- **Fuller attendance.** Mark present, absent, excused or sick per meeting; every past record can be edited or deleted from the course's attendance screen.
- **Bring list per course.** The bring list is per course, editable, reorderable and checkable item by item.

### Improvements

- **Today shows the owner.** Every card in the Today list carries its category or course name in the subtitle.
- **Class schedule meets the calendar.** Class days glow in the month grid, and the schedule screen is rebuilt around grouped weekday cards with inline edit and delete.
- **One roof per course.** Attendance, the bring list, the class schedule, files and grade prediction all live inside a course's detail screen.
- **Selection bars stay below.** Bulk action bars dock to the bottom, consistent across Today, Inbox, Categories and Tasks.

### Bug fixes

- **No more controller crashes on dialog close.** Text field controllers are disposed after the closing animation instead of cutting it off.
- **Dead screens removed.** Nine placeholder screens and the old categories helper were never wired to anything and are gone for good.

## v1.11.0

Lekas can now check for a newer release on its own: Settings shows the installed version, asks GitHub on tap, and a quiet once a day check speaks up only when a newer APK exists.

### New features

- **Update check.** The Settings version tile checks the latest GitHub release on tap; when a newer one exists it offers the direct arm64 APK download or the release page. A quiet once a day check runs on launch with a single snackbar and a Download action, disableable in Settings.
- **One request, nothing more.** The check is a read-only GET against the public GitHub releases API; no data is sent, there is no account, analytics or telemetry, and turning it off leaves the app fully offline as before.

### Improvements

- **Shared filter building blocks.** The filter sheet and the search screen now share the status chips and the sort order list, so the two cannot drift apart again.

## v1.10.0

Lekas replaces the Categories tab with a Semester tab, puts a filter system and category grouping on the task lists, and fixes the layout bugs in the task sheet and the tab screens.

### New features

- **Semester tab.** The category tab is now Semester: an active-semester hero with course count, task progress and an overdue badge, the course list below it, and every other semester one tap away. Creating, renaming, activating and deleting a semester all live there; existing spaces keep their period, which becomes their semester on upgrade.
- **Task category filters.** Task lists can filter by category, status (not done or done) and sort order (nearest deadline, farthest deadline, recently created, highest priority) through one shared sheet; Search & Filter gained the same status and sort controls.
- **Group by category.** The task list switches between a flat list and groups by category, with per-group counts, so one course's tasks sit together.
- **Inbox searchable.** Global search now includes Inbox tasks; a task captured there is visible to every search.

### Improvements

- **One app bar per tab.** The duplicate header on every tab is gone; the shell owns the single bar, selection mode moved to a bottom action bar, and the calendar's month navigation and weekday labels live in the body.
- **Task sheet fits the screen.** The add-task sheet scrolls, clears the keyboard, and the priority control is a full width segmented button; the deadline row lost the floating clear icon for a labeled button.
- **Flat calmer design.** The notification permission banner sits on a soft surface tint instead of the dark red card; deadline and priority labels use the section style.

### Bug fixes

- **Add task sheet no longer overflows** with long labels or a small screen; the priority row no longer runs off the edge.
- **Double add button.** Today and the shell each carried an add action; the shell's is gone and the floating button stays.
- **Semester-safe backups.** A backup written before this release is repaired on import: an empty or active-less semester table gets a default active semester, so the Semester tab never opens empty.

## v1.9.0

Lekas renames spaces to categories, adds deadlines with time, asks for notification permissions, and polishes the flat brand theme.

### New features

- **Categories everywhere.** The whole app now calls courses and containers categories in EN and Kategori in ID, in text, tests and docs.
- **Deadlines with time.** Tasks can carry a deadline with time, picked with chips right on the deadline row, so reminders fire at the exact minute.
- **Notification permissions asked once.** After setup, Lekas asks for notifications and exact alarms the first time it runs, so reminders can actually fire; the flag lives in settings and the system dialog never appears on every launch.

### Improvements

- **Flat brand theme.** Cards, chips, buttons and snackbars follow one radius and palette: indigo primaries, soft containers, no card border, tighter typography scale.

## v1.8.0

Lekas adds an archived spaces list, permanent space delete, grouped drawer sections and a tidier spacing scale.

### New features

- **Archived spaces list.** The Wadah tab switches between Active and Archive with a segmented control. Archived rows wait there with one tap restore or permanent delete, and an empty state explains what the list is for.
- **Delete spaces for good.** A three-dot menu on each space, the archive list and the detail screen now offer delete with a confirm dialog: its schedule, attendance, notes, grade components and checklist are removed with it, and its tasks move to the Inbox instead of disappearing.
- **Grouped drawer.** The flat drawer is grouped into labeled sections: tasks first, then data tools (backups and the reminder checker), then housekeeping.

### Improvements

- **One spacing scale.** Padding and margins follow multiples of four through the theme, cards use one radius, and the typography scale is explicit in both modes.

## v1.7.0

Lekas adds a PIN app lock and tap to manage calendar days.

### New features

- **App lock.** A four to six digit PIN (set in Settings, App Lock) gates the app whenever it comes back to the foreground. Only a salted hash is stored, so no PIN ever sits in the database. Changing and disabling always ask for the current PIN first.
- **Calendar day actions.** Tapping any day opens its due tasks, which can be ticked off and managed in bulk like every other list. Today is highlighted with the dot that marks days with tasks.

## v1.6.0

Lekas adds bulk selection everywhere, drag to reorder, a level switch, and a refreshed interface.

### New features

- **Bulk select everywhere.** Long press any task row in Inbox, Tasks, Search, Trash or Spaces to select it and run the same actions as Today (complete, priority, move, delete) plus select all. Trash adds bulk restore, Spaces adds bulk archive.
- **Edit spaces, delete tasks.** Spaces can be renamed and edited from the list or the detail screen, tasks can be deleted from the detail screen, all with undo. Spaces and subtasks also drag into your own order, saved between launches.
- **Level switch without reinstall.** Settings has a Level row (College/School) that applies to every space at once. The level chosen at setup is remembered, and space detail shows it as a readable label.
- **Refreshed interface.** Brand gradient bands carry the logo in the drawer and setup, add buttons are extended, empty lists use one illustrated state, and the tab title crossfades between destinations.

### Bug fixes

- **Undo banner clears on time.** The banner now shows once for five seconds, and a new one replaces the old instead of queueing behind it.
- **Task edit keeps its state.** Editing no longer reopens done tasks or unpins pinned ones, the container list loads the spaces, and a past deadline stays pickable.
- **Old backups import.** Space rows from pre-v1.6.0 backups without a drag order import with the default order.
- **Old databases upgrade to schema 4.** The spaces drag order column migrates cleanly: existing data and indexes are preserved.

## v1.5.1

Lekas refreshes the app icon from a bolt to a bold check.

### New features

- **Refreshed app icon.** The bolt is replaced with a bold white check on the same indigo to violet gradient, including the launcher icon, the rounded and adaptive variants, and the in app logo. The check stays clear at small sizes.

## v1.5.0

Lekas ships a new logo, a refined theme and smoother, lighter lists.

### New features

- **New app logo.** A white bolt on an indigo to violet gradient now marks the launcher icon, the onboarding screen and the navigation drawer, with round and adaptive variants for older and newer Android versions.
- **Polished interface.** Bars, cards, the bottom bar and task rows share one refined theme: flatter app bars, outlined cards, filled icons on the open tab, and a ringed priority dot on every task row.
- **Smooth list animations.** Cards on Today and Inbox fade and slide in with a short stagger, and the setup screen shows a stretching step indicator. All animations finish quickly and leave no layer behind, so scrolling stays light.

### Improvements

- **Smaller download.** The unused Cupertino icon font is removed and the bundled Inter fonts are subset to the glyphs the app uses, which cuts the bundled font data by over 1 MB.
- **Lighter lists.** Settled rows return their child without an extra opacity layer, so long lists stay cheap to draw.

## v1.4.2

Lekas fixes the black screen after setup and makes the language choice respond.

### Bug fixes

- **No more black screen after setup.** Finishing the first run popped the root route, which emptied the navigator and left the screen black on real devices. The setup now hands over to the home screen in place, with no empty frame in between.
- **The setup language choice responds.** The language and level buttons now show which option is picked (filled with a check) and crossfade between states, and the picked language applies immediately instead of only at the last step.

## v1.4.1

Lekas fixes the release crash caused by the shrinker stripping WorkManager classes.

### Bug fixes

- **No more force close on launch.** The release shrinker stripped the WorkManager database classes that Android initializes before the first frame, so the release APK died the moment it opened on real devices while debug builds kept working. The classes are now preserved, and the app opens normally.

## v1.4.0

Lekas adds one tap theme presets and hero transitions into task detail.

### New features

- **Theme presets.** One tap applies a whole look: Midnight switches to a dark deep indigo, Sunset warms the app orange, Forest cools it emerald, and Default returns everything to the built in style.
- **Light and dark preview.** The accent picker shows what each seed produces in both brightnesses before you commit to it, with swatches drawn from the real generated palette.

### Improvements

- **Hero transitions.** Opening a task from Today carries its title into the detail screen and back as one continuous motion.
- **Safer transitions.** Only the Today list opts into hero flights, so screens that stack over each other can never collide on a shared tag.

## v1.3.0

Lekas adds accent colors, four font sizes and bundled Inter typography.

### New features

- **Accent color.** Pick the color of the whole app in Settings: twelve curated seeds plus the built in indigo, applied to every screen and control at once.
- **Font size.** Four text sizes that multiply the phone's own accessibility scale, so the system setting keeps working underneath.
- **Inter typography.** The app ships the Inter typeface in four weights, giving headings, cards and chips a distinct tidy voice.

### Improvements

- **Scroll aware add button.** The add button slides away while scrolling down and returns on the first upward scroll.
- **Section counts.** Every Today section header shows how many tasks sit in it as a quiet pill.
- **Gentle entrances.** The empty Today screen fades and scales in once instead of popping.
- **Leaner rebuilds.** Cards receive their urgency score precomputed, and lists skip automatic keep alives.

## v1.2.0

Lekas shares one smooth motion across the interface and makes long lists lighter to draw.

### Improvements

- **Shared motion.** Tab switches, page pushes and card actions now use one easing curve and timing, so every movement reads as the same calm motion.
- **Selection animation.** Marking a task in multi select crossfades the check over the priority dot instead of swapping it instantly.
- **Modern surfaces.** Cards, snackbars, dialogs, sheets and form fields follow one Material 3 shape language, and every modal sheet gains a drag handle.
- **Calmer drawer.** The drawer opens with a compact branded header instead of a full grey block.
- **Friendlier empty state.** An empty Today screen shows a tinted check icon and a centered title instead of a grey glyph.
- **Lighter lists.** The urgency score sits in a quiet pill, the swipe reveal is rounded like the cards, and the last task scrolls clear of the action button.

## v1.1.0

Lekas adds task dependencies and smarter Quick Add and pulls finished screens into the menus.

### New features

- **Task dependencies.** A task can require other tasks to be finished first: blocked tasks wait in their own section, a finished prerequisite sends one "ready to start" notice, and a save that would close a loop is refused.
- **Finished screens in the menus.** Spaces, calendar, statistics, backup, trash and the reminder checker are reachable from the drawer and settings.
- **Clipboard paste in share intake.** Several clipboard lines become one candidate per line, added only when tapped.
- **Repeat chip in Quick Add.** One tap copies the space, type and deadline time from the last task.
- **Similar task suggestions.** A title close to an older task offers that task's subtasks and estimate as chips.

### Bug fixes

- **Reopen from the detail screen.** Reopening a finished task from its detail page works again.
- **Drawer closes before navigation.** Opening a screen from the home drawer no longer leaves the drawer behind it.
- **Trash back button.** The trash screen can be closed with a back arrow like every other screen.

## v1.0.1

Lekas starts on the home screen, keeps the Today list light, and fixes a batch of update time crashes.

### Improvements

- **Home screen first.** The app now draws the home screen immediately and fills the reminder schedule behind it, instead of opening on a spinner every time.
- **Only visible cards built.** The Today list lays out one card at a time, so a long list stays smooth and every tap no longer rebuilds the whole screen.
- **One stream per query.** Every watch call reuses a single query stream, so the refresh spinner stops flickering and the database stops re-querying on each rebuild.

### Bug fixes

- **No crash after an update.** The reboot and app update receiver now logs a failed reminder reschedule instead of taking the whole app down with it.
- **Deleted space cannot crash the filter.** Searching while the filtered space is deleted keeps the list open instead of throwing.
- **Permanent delete cleans up.** Deleting a task for good also removes its subtasks, tags, attachments, reminders and other child rows.
- **Readable dates in the task list.** The subtitle shows a formatted date instead of a raw timestamp down to the milliseconds.
- **Task detail scrolls.** The detail screen scrolls on short screens and in landscape, and long badges wrap instead of running off the edge.
- **Late counts whole days.** A task due yesterday reads "1 day late" instead of "0".
- **Start up survives a bad stored route.** A route that cannot be read at launch falls back to the home screen instead of crashing.
- **Late writes cannot touch a closed screen.** Three pickers in settings and Quick Add now stop when the screen is already gone.

## v1.0.0

Lekas ships its first public release with Quick Add, offline reminders, Today, widgets and bilingual support.

### New features

- **Quick Add parser.** One line of Indonesian or English becomes a deadline, course, priority, tag, subtasks, estimate and links, each shown as a chip you can keep or throw away (design 6.1 and 7.15).
- **Voice Quick Add.** A microphone sits in Quick Add and on its own screen, and spoken numbers such as "jam tujuh malam" turn into a deadline (design 7.1).
- **Local reminders.** H-3, H-1, 3 hours and 30 minutes before a deadline, quiet hours from 22.00 to 06.00, plus morning, night and weekly summaries (design 5.4 and 5.22).
- **Today screen.** Urgency score with overdue, today and this week sections, swipe right to finish with undo, swipe left to postpone, long press for multi select (design 5.2 and 5.6).
- **Share intake.** Text shared from WhatsApp or any other app is split into candidates and parsed before it becomes tasks (design 6.2).
- **Four home screen widgets.** Exam countdown, today list, quick add button and next class, all fed through `home_widget` (design 7.8).
- **Attendance and focus.** Class attendance with the campus passing grade, absence quota warnings, and a focus mode capped at three tasks a day (design 5.19 and 5.24).
- **Two languages and dark mode.** Indonesian by default, English as an option, both in the interface and in the parser (design section 8).

### Improvements

- **Digest rebuilt on sync.** Morning, night and weekly summaries refresh when the app opens, the phone boots or a task changes, instead of waiting for a timer.
- **Widget refresh debounced.** A 400 ms debounce plus a 30 minute period keeps the launcher cheap while the data stays current.
- **Reminder budget.** A daily notification budget and quiet hours keep the phone from buzzing through the night.

### Bug fixes

- **Holidays clear the whole day.** A public holiday now skips every class of that day, not only the first slot.
- **Month names keep their day.** "25 oktober" and "october 25" land on the 25th instead of falling back to the end of the month.
