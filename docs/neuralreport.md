# Neural data validation (neuralreport) { #neuralreport }

## Overview

**neuralreport** is the tool we use to *validate* each DBP dataset. For a given
study and modality it runs an automated, end-to-end check that **meaningful
brain signal can be read out of each task**, and writes a browsable **HTML
report** with the result.

It is a **sanity check, not a scientific analysis**: it does not reproduce any
paper's result or report an effect size we would publish. It answers three
practical questions:

1. Does the whole pipeline run on this dataset (raw recording → task events →
   neural signal → features → model → time-resolved scores)?
2. Can a simple model recover the task's structure from the brain data, at a
   sensible time course?
3. Do per-subject and per-channel quality indicators look reasonable (bad
   channels, dropped subjects, class balance)?

A green report means the data is **analyzable and well-aligned**. It is the gate
every DBP recording should pass before it is used downstream.

!!! note "You do not need to know the internals"

    This page is written for the DBP team running or reading validations. You do
    not need to know how the underlying analysis library works. The authoritative,
    technical documentation lives in the
    [neuralreport repository](https://github.com/facebookexternal/brainai/tree/main/neuralreport-repo)
    (its `README.md` and the `neuralreport --help` output); this page points to
    the relevant sections rather than repeating them.

## Why we run it

- **Catch problems early.** Misaligned events, the wrong trigger channel, swapped
  condition labels, dead channels, or empty/sparse events all show up here,
  before they quietly corrupt later analyses.
- **Keep the cohort uniform.** Every DBP task × modality gets the *same* check,
  so a site- or version-specific difference (e.g. a task that stopped logging a
  field) becomes visible rather than silent.
- **One shared record.** Reports are collected into a single browsable site with
  a device × task index, so the whole team can see at a glance what has been
  collected and what passes.

## Scope for DBP

neuralreport is applied to the three DBP neural modalities, and to both the
multi-task battery (MTB) localizers and the games:

| Modality | What the validation does | Direction |
|---|---|---|
| **fMRI** | Predicts the slow BOLD response from a model of the stimulus | **encoding** |
| **MEG** | Predicts the stimulus/label from the fast brain signal | **decoding** |
| **iEEG** | Predicts the stimulus/label from the fast brain signal | **decoding** |

!!! info "Encoding vs decoding — the one concept worth knowing"

    Fast recordings (MEG, iEEG) are **decoded**: the model tries to read the
    stimulus or the participant's action *out of* the brain signal in a short
    window around each event. fMRI is **encoded**: because the BOLD signal is
    slow (it peaks ~4–6 s after an event), the model instead *predicts the BOLD*
    from a description of the stimulus over a ~0–12 s window, and the report
    shows where on the brain surface that prediction succeeds.

## What neuralreport does with each kind of event

DBP recordings carry a few kinds of events. neuralreport looks at the events and
**automatically chooses** an appropriate analysis for each. The table below is
the reference for *what analysis each kind of event drives* and *what we expect
to see*. "Today" is what runs now; "planned" marks enhancements we expect to add
as neuralreport develops.

| Event type | What it marks in DBP | Analysis (today) | What a good result looks like | Planned enhancement |
|---|---|---|---|---|
| **Stimulus** | A task condition or a salient in-game event (e.g. MTB `grid_hard`, `tower_stability`; game `level_complete`, `win`/`lose`) | Classify the condition from the brain signal (balanced accuracy vs chance = 1/number-of-conditions); for fMRI, encode the condition's onsets | Above-chance separation of conditions, peaking at a sensible latency; fMRI maps over the task's expected brain system | Also embed the condition *text* where conditions are semantically graded |
| **Action** | A gamepad / button-box press (which button, when) | Classify which button was pressed; for fMRI, encode press onsets | Clear signal over **motor cortex**, lateralized left/right — a strong positive control | Encode the button's *meaning* / finger once the button→finger map is fixed |
| **Text** | Words/sentences in Reading and the Theory-of-Mind stories | Turn each word into a language embedding, then encode (fMRI) / decode (MEG, iEEG) | Signal over the **language network**; sentences richer than nonwords | Contextual sentence embeddings in addition to per-word |
| **Video** | The Short-movie and Knot (action-observation) clips, and rendered game frames | Turn each frame into an image embedding, then encode/decode | Strong **visual-cortex** signal — the clearest positive control | — |
| **Audio** | Task/game sound (anticipated; not yet captured) | A spectro-temporal (lag-scanning) model of the sound → encode | Signal over **auditory cortex** | Enabled once audio is captured in DBP |

!!! note "neuralreport picks the analysis from the events"

    You do not configure the analysis per task. neuralreport inspects the events
    and routes each to the analysis above (this is *auto-routing*; see the
    [neuralreport README › Auto-routing](https://github.com/facebookexternal/brainai/blob/main/neuralreport-repo/README.md#auto-routing-a-config)).
    The report always prints the exact analysis it ran.

## What to expect per DBP task

The MTB localizers are chosen to drive well-known brain systems, which makes them
good validation targets: we know roughly what a healthy result should look like.
Use this as an interpretation aid — the point is a clear, above-chance,
sensibly-localized signal, **not** a specific number. These expectations are
still provisional and will be tightened once the first DBP data lands (see the
note under [Reading a report](#reading-a-report)).

| Task | Event type(s) used | What validation checks | Expected result (how to read it) |
|---|---|---|---|
| **Rest** | none (resting) | Functional connectivity (correlation for fMRI, covariance for MEG/iEEG) | Stable, recognizable within-subject networks; a data-quality check, not a decoding score |
| **Short movie** | Video | Visual-frame encoding/decoding | Strong visual-cortex signal — a top positive control |
| **Reading** (sentences, nonwords) | Text | Word-embedding encode/decode | Language-network signal; sentences > nonwords |
| **Theory of mind** (belief, photo) | Stimulus + Text | Condition classification + story text | Theory-of-mind network (e.g. TPJ / mPFC) stronger for belief |
| **Spatial working memory** (grid easy/hard) | Stimulus + Action | Condition classification | Above-chance easy-vs-hard; fronto-parietal involvement (fMRI) |
| **Verbal working memory** (numbers) | Stimulus + Action | Condition classification | Above-chance; fronto-parietal / language regions |
| **Visual search** (hard) | Stimulus + Action | Condition classification | Above-chance; attention / visual regions |
| **Intuitive physics** (stability, color) | Stimulus + Action | Condition classification | Above-chance stability-vs-color; parietal "physics" regions for stability |
| **Mental rotation** (hard) | Stimulus + Action | Condition classification | Above-chance; parietal involvement |
| **Motor** (left/right index, feet, tongue) | Action + Stimulus | Effector classification | Somatotopic motor cortex, clear left/right lateralization — a top positive control |
| **Action observation** (knot) | Video | Frame encoding/decoding | Visual + action-observation regions (premotor / parietal) |
| **Games** (COOM, Crafter, Rush Hour, Baba, MiniHack, SuperTuxKart, AI GameStore, Overcooked) | Action, Stimulus (salient events), Video, Audio (planned) | Button, salient-event and frame analyses | Motor cortex for actions, visual cortex for frames; naturalistic validation — interpretation is coarser, and salient-event coverage is still growing |

!!! warning "Games are validated more coarsely than localizers"

    The localizers are designed to isolate one system, so their expectations are
    sharp. The games are rich and naturalistic, so a game report mostly confirms
    that actions and frames produce sensible motor/visual signal. Which salient
    in-game events can be extracted today is still expanding (see the games SOP
    and the DBP study-reader notes).

## How to run it

The steps below produce and view a report. Anything beyond them (cluster
placement, caching, sharing a report directory with the team) is covered in the
[neuralreport README › Setup](https://github.com/facebookexternal/brainai/blob/main/neuralreport-repo/README.md#setup-environment-variables).

**1. Activate the environment.**

```bash
conda activate neuralset
```

**2. Point it at the data and at an output folder** (once per machine; add to
your shell profile). See the README's
[environment-variables table](https://github.com/facebookexternal/brainai/blob/main/neuralreport-repo/README.md#setup-environment-variables)
for the full list.

```bash
export NEURALSET_STUDY_FOLDER=/path/to/studies            # where the DBP data lives
export NEURALREPORT_OUTPUT_DIR=/path/to/shared/neuralreports  # where reports are written
```

**3. Run the validation** for the modality you want. Use the DBP study name (or
an alias); names are matched case-insensitively.

```bash
# fMRI, a quick check on a few subjects, one report per task:
neuralreport DBP-fMRI --all-event-types --tier light

# the MEG / iEEG halves:
neuralreport DBP-MEG  --all-event-types --tier light
neuralreport DBP-iEEG --all-event-types --tier light
```

| Study | Name to type | Aliases |
|---|---|---|
| fMRI | `DigitalBrainProjectFmri` | `DBP-fMRI`, `MT_DBP_pilot` |
| MEG | `DigitalBrainProjectMeg` | `DBP-MEG` |
| iEEG | `DigitalBrainProjectIeeg` | `DBP-iEEG` |

- `--all-event-types` gives **one report per task/event type** (DBP is a
  multi-task study). Omit it for a single representative analysis.
- `--tier light` runs on a few subjects for a fast turnaround; `--tier full`
  runs all subjects. On a cluster, SLURM placement is read from the environment —
  see the README.

**4. View the reports.** This serves the whole report site (with the device ×
task index) over HTTP:

```bash
neuralreport serve
```

For every option, run `neuralreport --help` (and `neuralreport validate --help`)
or see the
[neuralreport README › How to run a validation](https://github.com/facebookexternal/brainai/blob/main/neuralreport-repo/README.md#how-to-run-a-validation).

## Reading a report

A report has an **Overview**, an interactive **Events** browser, the
**Decoding** (fast devices) or **Encoding** (fMRI, including brain-surface maps
and a network breakdown) result, per-channel/subject **QC**, **Connectivity**,
and the exact configuration used. The full section list is in the
[README › What's in a report](https://github.com/facebookexternal/brainai/blob/main/neuralreport-repo/README.md#whats-in-a-report).

Each analysis also gets a one-word **verdict** you can scan without reading the
plots:

| Verdict | Plain meaning |
|---|---|
| `ok` | Passes — signal is present at a sensible latency |
| `fail` | Clearly wrong (e.g. below chance): a sign of a real problem |
| `alignment_suspect` | No reliable signal, or inconsistent across subjects — often an event-timing/alignment issue |
| `latency_suspect` | Signal is there but peaks at the wrong time |
| `leakage_suspect` | Suspiciously high — check for information leaking between train and test |
| `no_signal_check` | Chance level unknown, so pass/fail can't be judged automatically |

A healthy DBP recording should read **`ok`** for its strong positive controls
(movie/visual, motor, reading). An `alignment_suspect` on a task you expect to
work is the usual first sign of an events/trigger problem worth chasing.

!!! warning "Early on, read verdicts and expectations loosely"

    The thresholds and the per-task expectations above are **provisional** — they
    will be **refined once we have the first batch of real DBP data** and can see
    what "normal" looks like for each task, modality, and site. Until then, treat
    a verdict (and the expected-region notes) as **a prompt to look more closely,
    not an automatic sign that something is wrong**.

    How literally to take a result depends on the check: a `fail` or
    `alignment_suspect` on a **strong positive control** (movie/visual, motor,
    reading) is worth taking seriously straight away, whereas a weak or
    off-latency result on a **subtle contrast or a game** is expected to be noisy
    at this stage and mostly tells us where to tune the checks. When in doubt,
    open the report and look at the plots rather than acting on the one-word
    verdict alone — and flag surprising results so we can calibrate the
    thresholds.

## Who to ask

For the tool itself (options, errors, cluster setup), see the
[neuralreport repository](https://github.com/facebookexternal/brainai/tree/main/neuralreport-repo)
and its `README.md`. For how a DBP task maps onto events (and which game events
are available), see the [multi-task battery](mtb-instructions.md) and
[games](games.md) pages.
