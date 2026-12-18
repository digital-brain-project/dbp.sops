# Event data formats for automatic reading { #data-format }

!!! note "Why this page"

    For [neuralreport](neuralreport.md) to validate a task automatically, it has
    to read that task's events without any study-specific code. This page
    defines the target format every DBP task should converge on, and the
    concrete changes needed to get there. It is a format target, not a
    conversion recipe — *how* a lab produces the files is up to its tooling.

## Overview

The goal is that every task/run ships two things neuralreport can read directly:

1. a BIDS `_events.tsv` — one row per event (stimulus, action, condition,
   block), timed relative to the neural-recording onset; and
2. a dataset-level `events.json` sidecar that declares the categorical
   vocabulary (its `Levels`).

With those in place, a recording loads through the generic BIDS reader
(part of [neuralset](https://github.com/facebookresearch/neuroai/tree/main/neuralset-repo)) —
no per-study parser, and decode targets (integer codes) are derived from the
declared `Levels`, so they are stable across subjects and sites. Rendered
video and audio stays in `frames.h5` (HDF5) and is not part of the events
contract.

!!! info "The `events.json` sidecar is the key enabler"

    A BIDS `events.json` can define, per column, a `Description` and a `Levels`
    map (every allowed categorical value → its meaning). Declaring `Levels` for
    the label columns gives a fixed, canonical vocabulary: labels can be
    validated, and stable integer codes derived once at the dataset level —
    rather than inferred per file (which shifts codes whenever a run happens to
    be missing a condition).

## The target: one events contract (all tasks)

| Column | Type | Required | Meaning |
|---|---|---|---|
| `onset` | `float` | ✅ | seconds, relative to the first volume/sample (acquisition trigger = t0) |
| `duration` | `float` | ✅ | seconds (`0` for instantaneous events) |
| `task` | `str` (categorical) | ✅ | task / game label |
| `condition` | `str` (categorical) | where applicable | sub-condition, as its own column (not concatenated into `task`) |
| `event_role` | `str` (categorical) | ✅ | `stimulus` \| `action` \| `instruction` \| `baseline` \| `block` |
| `stimulus_modality` | `str` (categorical) | where applicable | `visual` \| `audio` \| … |
| `code` | `int` | optional | stable integer encoding of the paired label column, taken from that column's `events.json` `Levels`; omit if `Levels` are provided (neuralreport derives it) |
| event-specific extras | varies | as needed | extra columns, e.g. `hand` / `finger` (`str`), `car` / `dir` (`str`), `game` (`str`), `episode_id` (`int`), `correct` (`int`/`bool`), `RT` (`float`) |

!!! tip "Types and missing values"

    Onsets must be relative to the neural-recording onset: the task waits for the
    acquisition sync trigger, and that trigger is t0 — the sync trigger itself
    is not an event row. Follow BIDS column types: `onset` / `duration` and any
    reaction times are numeric (`float`), categorical labels are strings
    with their allowed values declared in `events.json` `Levels`, and `code` is a
    stable integer. Every integer-coded field needs a defined mapping: `correct`
    is `1` (correct) / `0` (incorrect); `slot` is `1`–`4` (per the
    [response-device legend](#response-devices-and-buttons)); and a `code` takes
    its value from the paired label column's `Levels`. Plain identifier integers
    (`episode_id`, `block`, and the like) are sequential IDs, not coded
    vocabularies. A missing value in any column is the literal `n/a` (BIDS),
    never an empty cell.

## Response devices and buttons

The [cognitive tasks](#common-cognitive-tasks-arc-wcst-vcst-syllogism) already
solve button capture cleanly, and the **games and other tasks should follow the
same convention.** Whatever the physical device (keyboard, gamepad, button
box), a press is recorded as one of four device-agnostic slots (`1`–`4`),
and a small controls file (JSON) shipped with the task maps each physical
button to a slot and a human-readable label — e.g.
`{"controls": {"A": 1, "B": 2, "Y": 3, "X": 4}, "labels": {"A": "…", …}}`
(from `DBP_CogTasks_fMRI/controls/`).

**Recommendation:** every task family ships this same mapping alongside the data
and carries it into the events, so each button press resolves to a documented
legend — ideally extended with the hand/finger — rather than a raw index. One
shared legend per rig/task:

| Field | Type | Meaning | Example |
|---|---|---|---|
| raw index / code | `int` | device button number as logged (or multi-hot position) | `0`, `1`, … |
| `button` | `str` | device button name | `A`, `B`, `X`, `Y` |
| slot | `int` | device-agnostic response slot | `1`–`4` |
| `hand` | `str` | which hand it maps to | `left`, `right` |
| `finger` | `str` | which finger it maps to | `thumb`, `index`, `middle`, `ring`, `little` |

`slot` and the raw index / `code` are integers; `hand` and `finger` are
categorical strings whose allowed values are declared in `events.json` `Levels`
(like the other label columns).

This closes the games' current gap — multi-hot action vectors and
single-integer actions have no legend today — and keeps the
`code` / `hand` / `finger` columns consistent across the battery, cognitive
tasks and games.

## Multi-task battery (localizers)

**Current.** Already a BIDS `_events.tsv`, but with a compound
`trial_type = <task>_<condition>` (e.g. `demand_grid_hard`), no `events.json`
`Levels`, no `event_role` / `stimulus_modality` columns, and instruction rows
do not carry the task they precede.

**Target.** The common contract above.

!!! note "Changes needed"

    1. Add a dataset-level `events.json` with `Levels` for `task`
       (and `condition`). *This is the single biggest lever.*
    2. **Split** `task` and `condition` into separate columns (or declare the
       delimiter in `events.json`).
    3. Add an `event_role` column (`instruction` / `task` / `baseline`), and
       put the task name on the instruction row.
    4. Add a `stimulus_modality` column (all `visual` today).

Canonical `task` levels: `rest`, `movie`, `reading`, `theory_of_mind`,
`motor_localizer`, `demand_grid`, `verbal_wm`, `visual_search`,
`intuitive_physics`, `mental_rotation`, `action_observation`, `instruction`.

Once this is in place the battery reads through the generic BIDS base, and the
same path serves other MultiTaskBattery datasets (e.g. OpenNeuro `ds007276`).

## Common cognitive tasks (ARC, WCST, VCST, Syllogism)

These are the PsychoPy tasks in
[`DBP_CogTasks_fMRI`](https://github.com/digital-brain-project/DBP_CogTasks_fMRI):
Wisconsin Card Sorting (WCST), Verbal Card Sorting (VCST), ARC and Syllogism.
(Theory of Mind is not implemented yet.)

**Current.** As of the December 2026 data-format update, each run now writes a
BIDS long `_events.tsv` (one row per event) **and** a dataset-level `events.json`
sidecar, alongside the legacy wide `*_results.csv` (one row per trial) and the
PsychoPy `.log`. Onsets are in seconds on the scanner-trigger clock (trigger =
t0); pre-trigger instruction/button-check screens are written with negative
onsets, and each stage's `duration` is derived from the next stage's onset. The
events already carry `event_role`
(`instruction` / `stimulus` / `action` / `baseline`), `stimulus_modality`
(`visual`), the condition, and the response — chosen slot and resolved
button/finger (`chosen_slot`, `response_key`, `response_label`,
`response_finger`), plus `correct` and `RT` — so response decoding no longer
depends on parsing the `.log`. The `events.json` declares `Levels` for `task`,
`event_role` and the other categorical columns, and the four tasks share one
canonical `task` vocabulary (`wisconsin_card_sorting`, `verbal_card_sorting`,
`arc`, `syllogism`).

!!! info "These tasks now meet most of the target"

    The long-event pivot, the shared sidecar with `Levels`, trigger-relative
    onsets, and in-events response capture are all in place. What remains is
    mostly reconciling column names with the common contract below — not new
    instrumentation.

**Target.** The common contract above. The per-task structure already emitted:

| Task | `task` | condition column | event stages | response semantics |
|---|---|---|---|---|
| Wisconsin Card Sorting | `wisconsin_card_sorting` | `category` = sorting rule (`color`/`shape`/`number`) | stimulus → response → feedback | chosen reference card (slot `1`–`4`); `correct`, `RT` |
| Verbal Card Sorting | `verbal_card_sorting` | `category` (e.g. `semantic_category`) | stimulus → response → feedback | chosen card (slot `1`–`4`); `correct`, `RT` |
| ARC | `arc` | `difficulty` (`hard`/…); `task_name` = puzzle id | train1 → train2 → test (stimulus) → response → feedback | slot 1 = accept / 2 = reject vs `answer`; `correct`, `RT` |
| Syllogism | `syllogism` | `difficulty`; `syllogism_condition` (`neutral`/…); `logic_id` | read premises → query (stimulus) → response → feedback | slot 1 = valid / 2 = invalid vs `is_valid`; `correct`, `RT` |

(All four are `stimulus_modality = visual`.)

!!! note "Remaining: reconcile names with the common contract"

    1. Align the response/condition column names to the shared contract — e.g.
       `category` → `condition`, `chosen_slot` → `slot`,
       `response_finger` → `finger` — so the battery, cognitive tasks and games
       use one vocabulary.
    2. Keep stable codes derived from the `events.json` `Levels` (no separate
       `code` column needed), and keep the single shared sidecar consistent
       across all four tasks.
    3. Keep the canonical `task` names aligned with the battery's `task` levels.

## Games (gameplay)

**Current.** Raw `fmri-gym` logs — `manifest.json`, per-block `events.jsonl`,
and `frames.h5` — which are not BIDS. Salient events are currently
reconstructed by diffing per-frame game `state`.

**Target.** One BIDS `_events.tsv` per run (plus the shared `events.json`),
with the video left in `frames.h5`. At a high level, the engine should emit the
run's salient moments as rows following the contract above; the per-game target
vocabulary is below. (We are not prescribing the conversion mechanism.)

Common game columns follow the contract, with `task` = game id (`str`),
`event_role` ∈ {`stimulus`, `action`, `instruction`, `block`} (`str`), and
extras such as `game` (`str`), `backend` (`str`), `episode_id` / `block`
(`int`); actions additionally carry `code` (`int`) and `hand` / `finger`
(`str`), and Rush Hour carries `car` (`str`) / `dir` (`str`).

| Game | Stimulus event labels (target `Levels`) | Extra columns | Additional events to consider capturing |
|---|---|---|---|
| **Rush Hour** *(reference)* | `select`, `move`, `blocked`, `wrong_axis`, `solve` | `car`, `dir` | — (already explicit) |
| **Fluid Sort** (`game1`) | `level_complete`, `pour_move`, `undo` | `src`, `dst`, `color` | invalid / blocked pour |
| **Jetpack Run** (`game4`) | `death`, `coin` | — | death cause / collision |
| **Extract** (`game7`) | `win`, `lose`, `enemy_killed`, `pickup` | — | health / damage taken; weapon-fire onset |
| **Bubble Shooter** (`game8`) | `level_clear`, `shot_fired`, `bubble_pop`, `swap` | `shooter_angle` | shot outcome (match / miss, bubbles popped) |
| **Baba Is You** | `win`, `lose` | — | rule-change / transformation events |
| **All games** | `fixation`, `episode_start` (stimulus); `instruction` (text); `GameBlock` (block); button `press` (action) | `game`, `episode_id` | — |

!!! tip "The last column is optional"

    The "additional events" above — plus a documented per-game `reward`
    stream (usable as a regressor or an event) — are enrichments worth
    *considering* for explicit capture. They would make the games richer to
    model, but none is required for a run to read as valid BIDS.

!!! note "Cross-game changes needed for auto-reading"

    These format/alignment items do matter for reading the data:

    - **`episode_end` timestamp** — `episode_start` has a timestamp but
      `episode_end` does not, so outcome events must be back-dated to the last
      frame. *Highest priority for alignment.*
    - **Explicit, onset-locked event markers** — ideally a Rush-Hour-style
      discrete `event` field for the AI Game Store games, rather than requiring
      events to be reconstructed from per-frame `state` deltas.
    - **Action-vector / button legend** — a documented index → button →
      finger / hand map (the multi-hot action vectors and single-integer actions
      have no legend today), following the
      [response-device convention](#response-devices-and-buttons) used by the
      cognitive tasks.
    - **Baba board legend** — document the board channel legend and
      `play_state` so the state can be interpreted.

## De-identification

Every file that ships for analysis must be free of personally identifying
information. The events themselves are mostly safe — it is the surrounding
metadata where identifiers hide.

!!! warning "Relative onsets are safe; absolute timestamps are not"

    Event `onset` / `duration` are **seconds relative to the acquisition
    trigger** (t0) and carry no identifying information — keep them. What must be
    removed or shifted is any absolute wall-clock date/time that records
    *when* a participant was scanned.

- **Subject IDs** — study-assigned pseudonyms only (e.g. `sub-bc01`). Never names,
  initials, MRN, or date of birth. See [naming conventions](naming.md).
- **Wall-clock dates/times** — remove, or consistently date-shift per
  subject:
    - the `{date}` stamp in cognitive-task filenames
      (`..._<YYYY>_<MM>_<DD>_<HHMMSS>_results.csv` / `_events.tsv`);
    - absolute timestamps in fmri-gym `manifest.json` and PsychoPy `.log`
      headers;
    - `acq_time` in BIDS `*_scans.tsv` and `AcquisitionDateTime` in sidecar JSON.

    Keep only the relative onsets inside `_events.tsv`.
- **Host / account / path metadata** — scrub hostnames, usernames, and absolute
  home-directory paths (e.g. `/Users/<name>/…`) from `manifest.json`, rig config
  JSON, and `.log` files.
- **Free-text fields** — none are expected in the contract; if any custom column
  captures typed input, review it before sharing.
- **Participant media** — rendered game video in `frames.h5` is *stimulus*, not
  the participant, so it is fine. Any **face/webcam video, eye-tracking imagery,
  or voice audio** is identifying and must be handled per the study's
  data-sharing policy (drop, or restrict to controlled access).
- **Imaging** — anatomical deface and scan-date handling are covered in the
  [QA/QC](qa-qc.md) and acquisition SOPs; events simply inherit the
  de-identified subject label.

!!! note "Do it at the source"

    De-identification should happen at or near the acquisition site, before
    upload to the central store — not at analysis time.

## What this enables

- **All three** families — battery, cognitive tasks, games — read through the
  generic BIDS reader; the study-specific gameplay parser and the battery
  vocabulary class both largely disappear. The cognitive tasks already emit the
  long `_events.tsv` + shared `events.json`, so only name reconciliation remains.
- **Stable, comparable decode codes** derived from `events.json` `Levels`, so
  cohorts and sites stay aligned.
- neuralreport's existing auto-routing then operates on a principled,
  self-describing label set.

## Learn more

- [Neural data validation (neuralreport)](neuralreport.md) — the validation this
  events format feeds into.
- [Multi-task battery](mtb-instructions.md),
  [common cognitive tasks](cognitive-tasks.md) and [games](games.md) — the task
  content these events describe.
