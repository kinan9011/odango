# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

FluffyChat: Flutter Matrix client (AGPL-3.0). Targets Android, iOS, web, Linux, macOS, Windows. Flutter version pinned in `.fvmrc` (CI reads it). Rust needed (vodozemac E2EE).

## Commands

```sh
flutter pub get
flutter run                                  # debug on host platform
./scripts/prepare-web.sh                     # once before web run/build (vodozemac WASM, LiveKit e2ee worker)
flutter build web

flutter test                                 # unit/widget/golden tests (goldens assume TZ=Europe/Berlin, as CI sets)
flutter test test/swipe_to_reply_test.dart   # single file
flutter test --plain-name "<name>"           # single test
dart run golden_screenshot:download_apple_fonts   # needed for golden/screenshot tests (CI does this)

./scripts/prepare_integration_test.sh        # needs docker (Synapse); run before every integration run
flutter test integration_test/mobile_test.dart
```

CI lint gate (`.github/workflows/integrate.yaml`) — all must pass:

```sh
dart format lib/ test/ --set-exit-if-changed
flutter analyze
dart run dart_code_linter:metrics analyze lib
dart run dart_code_linter:metrics check-unused-code lib
dart run dart_code_linter:metrics check-unused-files lib
dart run dart_code_linter:metrics check-unused-l10n lib
dart run license_checker check-licenses -c licenses.yaml --problematic
```

Also enforced in CI: no empty strings in `.arb` files (`grep '": ""'`), `pubspec.lock` up to date, no commented-out Dart code ending in `;`, no unused deps (`dependency_validator`), no unused translations (`sweeper`).

## Architecture

- Entry: `lib/main.dart`. Init order: `AppSettings.init()` → vodozemac init → `ClientManager.getClients()` → `FluffyChatApp`. Android also runs a background-push isolate (`mainIsolateReceivePort`, `utils/background_push.dart`, `notification_background_handler.dart`); startup waits for it.
- Business logic lives in the `matrix` Dart SDK (`Client`, `Room`, `Event`). Repo extends it via extensions in `lib/utils/matrix_sdk_extensions/` rather than own models. Multiple accounts = multiple `Client`s, managed by `utils/client_manager.dart`, exposed via `Matrix.of(context)` (`lib/widgets/matrix.dart`).
- Routing: `go_router`, routes in `lib/config/routes.dart` (`AppRoutes`, with logged-in/out redirects), router instance in `widgets/fluffy_chat_app.dart`. Two-column desktop layout: `widgets/layouts/two_column_layout.dart`.
- Config: `lib/config/app_config.dart` (constants), `setting_keys.dart` (`AppSettings` typed prefs on `SharedPreferences`; also loaded from web `config.json` and MDM on Android/iOS — see `config.sample.json`, `android/app/src/main/res/xml/app_restrictions.xml`).
- UI imports `package:material_ui/material_ui.dart`, NOT `package:flutter/material.dart`.
- Calls: Matrix RTC via LiveKit (`utils/matrix_live_kit_calls`, `pages/call`).
- SQLite storage via sqlcipher (`hooks.user_defines.sqlite3` in pubspec); DB code in `utils/matrix_sdk_extensions/flutter_matrix_dart_sdk_database`.

### Controller/View split (`lib/pages/<feature>/`)

Controller = `StatefulWidget` + `State` subclass named `*Controller` (holds state + action methods); `build` returns a stateless `*View` that takes the controller as only param. Views contain no logic; actions are zero-arg methods on controller so view can pass them as callbacks. Non-trivial calculation → helper in `lib/utils/`. Newer code also uses `ViewModelBuilder` (`widgets/view_model_builder.dart`, `ValueNotifier`-based view models, e.g. `pages/chat/recording_view_model.dart`). File names lower_snake_case.

### Localization

Source of truth: `lib/l10n/intl_en.arb`. Other `.arb` files are managed by Weblate — do not edit them. Generated `lib/l10n/*.dart` is gitignored (produced by `flutter pub get`/`flutter gen-l10n`); import via `package:fluffychat/l10n/l10n.dart`. `/command` hints: add `commandHint_<lowercase>` to `intl_en.arb`, run `scripts/generate_command_hints_glue.sh` to regenerate `lib/pages/chat/command_hints.dart`. After adding a locale run `scripts/generate-locale-config.sh`.

## Conventions (from CONTRIBUTING.md)

- Prefer simple; no abstraction unless used in 2+ places. Avoid `else` — use guards, early returns, `switch`.
- No code comments except to mark workarounds (link upstream issue) or explain unusual *why*.
- Do not add functionality in platform dirs (`android/`, `ios/`, etc.); platform code goes through external packages. Keep dependencies minimal.
- Conventional Commits, signed, one commit per PR, rebase not merge. Every file carries SPDX license header (`scripts/update-license-headers.sh`, `REUSE.toml`).
- Lint specifics in `analysis_options.yaml`: single quotes, trailing commas required, `prefer_final_locals`, `omit_local_variable_types`, `directives_ordering`, `avoid_returning_widgets`, `avoid-dynamic`.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- For codebase questions, first run `graphify query "<question>"` when graphify-out/graph.json exists. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).

<!-- jaira:start -->
<!-- jaira:version 0.6.12 -->
## Task tracking: jaira

This repository has a jaira board (`.jaira/`). Multi-step work is tracked
there as markdown tickets so it survives session boundaries.

Capturing and picking work:

- `jaira create <title> --goal <...> --context <...> --dod <...>` — one call files a
  complete ticket; without a goal, a definition of done, the context it came from
  and an assignee it cannot leave the backlog
- the context is the only record of why a ticket exists. Write it for someone who
  was not in this conversation and reads it weeks from now: what is wrong today,
  what triggered it, what is already known or ruled out. Write it as if that
  reader has mild ADHD and knows none of what you know — lead with what is wrong,
  short concrete lines with one point each, names and paths rather than
  adjectives, no jargon and no preamble. It may span several lines, but someone
  should be able to act after the first two. If acting on it would need a
  question answered first, it is not finished
- a ticket you find while working another one follows on from it: on that
  ticket's branch (`feat/a3k9qp`) `jaira create` sets `follows` to it by itself and
  says so; `--follows none` when the new ticket is unrelated
- `jaira list --actionable --json` — everything that could be started right now
- `jaira next --json` — the single next actionable ticket
- `jaira tags` — the tags this board already uses, with how many open tickets
  carry each. **Read it before you tag anything** and reuse the name that is
  already there for that subject; never invent a synonym — "ui", "frontend" and
  "gui" on one board are three names for one thing and filter to nothing.
  `jaira tag <id> <name>...` adds tags, and `jaira create --tag <name>` sets them
  at capture. A name jaira has not seen is new and gets a colour in the
  hand-editable `.jaira/tags`; the board filter and `jaira list --tag <name>`
  read them back
- `jaira milestone ls` — the milestones this board already has, with how many
  tickets each holds. **Read it before you create one** and reuse the name that
  is already there; "q4" and "quarter-four" are two names for one round of work.
  `jaira milestone create <name> [id...]` starts one, `add`/`rm <milestone> <id>...`
  put tickets in and take them out, `rename <old> <new>` changes only its name,
  and `jaira logbook <milestone>` files it once its tickets are finished. A
  milestone lives in `<name>-<ID>.md`; give a command its name, its ID or
  `<name>-<ID>` — a command that writes refuses a name two carry (exit 3) and
  names both forms, while `jaira list --milestone <name>` shows both.
  `jaira milestone create|set <name> --after <a,b>` places it on the Milestone
  Roadmap, and `jaira milestone set <name> --no-roadmap` takes it off again
- `jaira epic ls` — the features this board is built out of, each with done X of Y
  (follow-ups counted); an epic is a description plus a ticket list on its own
  ref, not a ticket. `jaira epic show <name>` lists its tickets, `jaira epic add
  <name> <id>...` sorts tickets in, `jaira epic ls --unassigned` lists the rest
- `jaira boards` — the boards of this repository and what each is for. A ticket
  runs through the lanes of the board it is on, so where this lists more than
  `default`, **read it before you create one** and file the ticket on the board
  its subject belongs to: `jaira create --board <name>`. `list` and `next` show
  today's board; `--board <name>` shows another, and `jaira set <id>
  board=<name>` moves a ticket across

Working a ticket:

- `jaira claim <id>` — take it first; other sessions read this board too
- `jaira show <id> --for-lane <lane> --json` — the lane's prompt, the bounded input,
  the model tier, the outputs the lane expects back, and `mode`. Empty — the
  usual case — means the lanes run autonomously. `conversational` means a person
  asked to read along: show the diff after every definition-of-done item instead
  of at the end and wait for them; you still commit yourself as always. Answering
  a design question does not make a ticket conversational; only that request does.
  Read it off the ticket, never off the line that started you — that is what
  makes it survive a killed session
- `jaira dod <id> <n> --done --proof "<file:line or test name>"` — tick an
  acceptance criterion and say what makes it true. These are what the terminal
  lane's gate reads: one left unticked refuses the move however finished the
  work is, and it refuses it at the end, when the cost of finding out is
  highest
- `jaira dod <id> <n> --doing|--done --plan` — the method, a second and
  separate list. Ticking the plan does not tick the definition of done
- `jaira note <id> <text>` — at every pause, write down what the repository does
  not already say: dead ends, why this and not that, what you had to find out.
  Not what the checklist and git already record. A killed session never gets a
  turn to write anything down, so do not save it for the end
- `jaira move <id> --to <lane> --what <...> --why <...> --resolves <...>` — finish
  the step. The three outcome flags belong to the lane that produces the outcome
  (in-progress); every later lane reads it, moves without them, and is refused
  when it would replace it. jaira works out the commit list itself from git
  history — the union of the ticket file's own history and commits naming its
  id — so nothing needs to be typed here; it is written onto the ticket once,
  when the ticket leaves the board
- `jaira resume` — work left in progress, with everything recorded about it
- when jaira reports a newer release (`jaira next`, `resume`, `claim` and `move`
  print it on stderr), first run `jaira self upgrade --check` and
  `jaira update --roles --lanes --dry-run`, which write nothing,
  show the user what they report and ask the user once whether to update.
  Only on a yes run `jaira self upgrade`, then `jaira update --roles --lanes`;
  without one run neither, and after a no do not ask again in this session
- **every commit names the ticket id** — `fix(A3K9QP): ...`. jaira derives a
  ticket's commit list from two sources: the history of the ticket file itself,
  and the commits that name its id. The first source is thin by design (see the
  point on lanes that change no code), and on a board that has not been shared
  yet (`jaira init` keeps `.jaira/` out of git until `jaira share`) it does not
  exist at all — so the handle in the subject line is what the list is actually
  built from. Leave it out and the list stays empty and the move into the last
  lane is refused
- **the ticket rides with the code, never on its own.** Move the ticket first,
  then `git add` the changed file under `.jaira/tickets/` alongside your source
  changes and commit them together. A reviewer then sees the change and what it
  was for in one place, instead of a diff whose ticket is still in whatever
  state the last commit left it. On a board not shared yet (`.jaira/` stays out
  of git from `jaira init` until `jaira share`) there is no ticket file to add
  or commit — commit the code alone, and the handle in its subject is the
  whole link. The next point holds there all the more; only its sentences
  about the ticket file fall away
- **a lane that changed no code commits nothing.** critique, testing and review
  leave a note and a lane change and no source change; a commit carrying only
  that is bookkeeping, and a branch with one of them per lane hides the work
  inside it. Leave the ticket file modified in the worktree — the next commit
  that carries code takes it along; if no further code commit follows, the
  commit that files the ticket away with `jaira logbook <id>` carries its
  final state. Nothing is lost by waiting: the lane's writes are already on
  the ticket. A ticket you create commits nothing either: it travels on its
  ref, everybody sees it there, and `jaira pull <id>` brings it into the
  branch that works it. Only when `jaira create` reports it as a file on your
  disk — the board has no usable remote — commit it, or nobody but you knows
  it exists
- `jaira logbook <id>` — once a ticket reaches the terminal lane, stamps its
  commits and files it under `.jaira/logbook/<you>-<date>/`, taking it off the
  board. `jaira restore <file>` brings it back
- `jaira reject <id> --why <text>` — a ticket that will not be done is
  rejected, not archived, so the archive says why. That is a person's call:
  without `--force` it refuses with exit 3, and `--force` is not yours to
  pass — move the ticket to the human lane with `--question "reject? reason:
  ..."` instead

`jaira <command> --help` for everything else.

Do not edit files under `.jaira/tickets/` directly; the CLI is the write path.
An agent cannot move work on out of the human review lane — a person accepts it there.
Sending it back to an earlier lane is not an acceptance and needs no --force.

A `jaira:local` marker — an HTML comment of that name — added by hand anywhere
inside this block makes everything between it and the end marker survive the
next regeneration. Nothing writes it for you, and there is none here until
somebody adds one; project-specific rules belong behind it rather than fighting
this note from outside the block.

## This board's lanes

Order: backlog → brainstorm → todo → pre-process → in-progress → human → review → signoff → done → blocked

- `backlog` — no agent step; move through it
  Captured but not yet specified enough to work on.
- `brainstorm` — yours to work; tier strong; must produce goal
  Working out what the ticket should even be.
- `todo` — no agent step; move through it
  Specified and ready to be picked up.
- `pre-process` — yours to work; tier strong; must produce plan
  Working out how the change will be made.
- `in-progress` — yours to work; tier cheap; must produce outcome-what, outcome-why, outcome-resolves
  Carrying out the plan.
- `human` — **a person answers here** — you may move work in, and move it on once the question is answered; only with an open question (`--question`); without one, work passes it by
  Human in the loop.
- `review` — **fresh context** — an agent's, but not the one that carried the ticket here: hand it to a new agent; tier strong; must produce review-summary, review-gaps, review-verdict, review-check
  A second model has judged the diff.
- `signoff` — **a person's, not yours** — you may move work in, or send it back to an earlier lane, never on
  Reviewed by a model, waiting for a person to accept it or send it back.
- `done` — no agent step; move through it; terminal
  Accepted.
- `blocked` — no agent step; move through it; parking: work returns to the lane it left
  Waiting on an external dependency.

Nothing moves a ticket for you. There is no daemon and no runner: a lane's
prompt runs because a session ran it. Drive the board from the session you are
in — `jaira next --per-lane --json` says which lanes have work waiting and
which of them you are allowed to work, `jaira show <id> --for-lane <lane> --json`
hands you that lane's prompt and its bounded input, and `jaira move` puts the
result in the next lane. Work one lane to empty before starting the next, or
the lane nobody drives is the one that fills up.

Told to start or work a ticket, drive it this way yourself — lane by lane,
loops included — until it sits in a human lane, then continue once the human
has answered. The next lane is `next_lane` in `jaira show <id> --json`: it
passes a lane that only takes a question by, so a ticket with nothing to
decide goes on to the model review and reaches a person once, at the end.
Told an agent should work it, hand it to a subagent that babysits the ticket
through the same route.
<!-- jaira:end -->

## jaira model tiers (project rule, mandatory)

Lane `model-tier: strong` means Opus (`model: "opus"`). `model-tier: cheap` means Sonnet (`model: "sonnet"`).
Whoever starts a lane worker, review agent or bug hunt with the Agent tool must pass that `model` explicitly, reading the tier from `jaira show <id> --for-lane <lane> --json` (`model_tier`). Never rely on inheriting the parent's model.
A lane with no tier, and the dispatcher and teamlead themselves, follow the session default.
