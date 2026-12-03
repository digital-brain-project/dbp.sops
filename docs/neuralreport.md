# Neural data validation (neuralreport) { #neuralreport }

## Overview

**neuralreport** is the tool we use to *validate* each DBP dataset. For a given
study and modality it runs an automated, end-to-end check that **meaningful
brain signal can be read out of each task**, and writes a browsable **HTML
report** with the result.

The report answers three practical questions:

1. Does a complete analysis pipeline run end-to-end on this dataset (raw
   recording → task events → neural signal → features → model → time-resolved
   scores)?
2. Can a simple model recover the task's structure from the brain data, at a
   sensible time course?
3. Do per-subject and per-channel quality indicators look reasonable (bad
   channels, dropped subjects, class balance)?

A green report means the data is **analyzable and well-aligned**. Before any
complex downstream analysis, this is a gate that all DBP recordings should pass.
The executive board will use the report as part of the screening process when
assessing that collected data meets quality standards.

!!! note "Neuralreport documentation"

    The authoritative, technical documentation is the
    [neuralreport documentation site](https://facebookresearch.github.io/neuroai/dev/neuralreport/)
    (and the [source repository](https://github.com/facebookresearch/neuroai/tree/main/neuralreport-repo)
    plus `neuralreport --help`). This page points to the relevant sections
    rather than repeating them.

## Why run neuralreport

- **Catch problems early.** Detect misaligned events, the wrong trigger channel, swapped condition labels, dead channels, empty/sparse events, etc.
- **Keep the cohort uniform.** Every DBP task × modality gets the *same* check, which allows side-by-side comparisons to detect site- or version-specific differences (e.g. a task that stopped logging a field).
- **One shared record.** Reports are collected into a single browsable site with
a device × task index, so everyone can see at a glance what has been collected
and what passes.

## Scope for DBP

neuralreport is applied to the three DBP neural modalities, and to both the
multi-task battery (MTB) localizers and the games:

| Modality | How neuralreport analyzes it |
|---|---|
| **fMRI** | surface **encoding** over a ~0–12 s window (the brain-surface maps), plus **decoding** where the stimulus supports it |
| **MEG** | time-resolved **decoding** at precise latencies, plus **encoding** where the stimulus supports it |
| **iEEG** | time-resolved **decoding** at precise latencies, plus **encoding** where the stimulus supports it |

!!! info "Encoding and decoding — the one concept worth knowing"

    neuralreport runs two complementary checks, and **which one(s) apply to a
    task depends on both the neural modality and the stimulus modality**:

    - **Decoding** reads the stimulus or the participant's action *out of* the
      brain signal (e.g. which condition was shown, which button was pressed).
    - **Encoding** predicts the *brain signal* from a model of the stimulus
      (e.g. an image or word embedding); for fMRI this is what produces the
      brain-surface maps.

    Rich, continuous stimuli (images, words, sentences, video, sound) are
    analyzed **both** ways on all three modalities. Simple condition labels (a
    task condition or a button press) are **decoded**. The analysis time windows
    are adapted to the recording modality — fMRI over a slow ~0–12 s hemodynamic
    window, MEG and iEEG at fast, precise latencies — rather than *which*
    direction runs.

## Per-event breakdown of neuralreport analyses

DBP recordings carry multiple kinds of events. neuralreport looks at the events and
**automatically chooses** an appropriate analysis for each. The table below is
the reference for *what analysis each kind of event drives* and *what we expect
to see*. "Today" is what runs now; "planned" marks enhancements we expect to add
as neuralreport develops.

| Event type   | What it marks in DBP                                                                                                       | Analysis (today)                                                                                              | What a good result looks like                                                                                            | Potential adjustments                                                      |
| ------------ | -------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------- |
| **Stimulus** | A task condition or a salient in-game event (e.g. MTB `grid_hard`, `tower_stability`; game `level_complete`, `win`/`lose`) | Classify the condition from the brain signal (decoding; balanced accuracy vs chance = 1/number of conditions) | Above-chance separation of conditions, peaking at a sensible latency; on fMRI the task's expected brain system lights up | Also embed the condition *text* where conditions are semantically graded   |
| **Action**   | A gamepad / button-box press (which button, when)                                                                          | Classify which button was pressed (decoding)                                                                  | Clear signal over **motor cortex**, lateralized left/right                                                               | Encode the button's *meaning* / finger once the button→finger map is fixed |
| **Text**     | Words/sentences in Reading and the Theory-of-Mind stories                                                                  | Embed each word (language model), then **both** encode and decode it against the brain signal                 | Signal over the **language network**; sentences richer than nonwords                                                     | Contextual sentence embeddings in addition to per-word                     |
| **Video**    | The Short-movie and Knot (action-observation) clips, and rendered game frames                                              | Embed each frame (image model), then **both** encode and decode it                                            | Strong **visual-cortex** signal                                                                                          | —                                                                          |
| **Audio**    | Task/game sound (when captured)                                                                                            | A spectro-temporal (lag-scanning) model of the sound, **encoded and decoded** against the ongoing signal      | Signal over **auditory cortex**                                                                                          |                                                                            |

!!! note "neuralreport picks the analysis from the events"

    You do not need to configure the analysis per task. neuralreport inspects
    the events and routes each to the analysis above (this is *auto-routing*;
    see the
    [usage guide › Auto-routing](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html#auto-routing-a-config)).
    The report always prints the exact analysis it ran.

## Expected analyses and results for DBP tasks

The MTB localizers are chosen to drive well-known brain systems, which makes them
good validation targets. Use this as an interpretation aid — the point is a clear, above-chance, sensibly-localized signal, **not** a specific number. These expectations are
still provisional and will be tightened once the first DBP data lands (see the
note under [Reading a report](#reading-a-report)).

### Localizers

| Task | Event type(s) used | What validation checks | Expected result (how to read it) |
|---|---|---|---|
| **Rest** | none (resting) | Functional connectivity (correlation for fMRI, covariance for MEG/iEEG) | Stable, recognizable within-subject networks; a data-quality check, not a decoding score |
| **Short movie** | Video | Visual-frame encoding/decoding | Strong visual-cortex signal |
| **Reading** (sentences, nonwords) | Text | Word-embedding encode/decode | Language-network signal; sentences > nonwords |
| **Theory of mind** (belief, photo) | Stimulus + Text | Condition classification + story text | Theory-of-mind network (e.g. TPJ / mPFC) stronger for belief |
| **Spatial working memory** (grid easy/hard) | Stimulus + Action | Condition classification | Above-chance easy-vs-hard; fronto-parietal involvement (fMRI) |
| **Verbal working memory** (numbers) | Stimulus + Action | Condition classification | Above-chance; fronto-parietal / language regions |
| **Visual search** (hard) | Stimulus + Action | Condition classification | Above-chance; attention / visual regions |
| **Intuitive physics** (stability, color) | Stimulus + Action | Condition classification | Above-chance stability-vs-color; parietal "physics" regions for stability |
| **Mental rotation** (hard) | Stimulus + Action | Condition classification | Above-chance; parietal involvement |
| **Motor** (left/right index, feet, tongue) | Action + Stimulus | Effector classification | Somatotopic motor cortex, clear left/right lateralization — a top positive control |
| **Action observation** (knot) | Video | Frame encoding/decoding | Visual + action-observation regions (premotor / parietal) |

### Games

Every game is checked the same way — button presses (**Action**) and rendered
frames (**Video**), plus any salient in-game events (**Stimulus**) that are
logged. Interpretation is coarser than for the localizers (see the note below).

| Game                        | Stimulus events logged (if any) | What validation checks                                | Expected result (how to read it)                  |
| --------------------------- | ------------------------------- | ----------------------------------------------------- | ------------------------------------------------- |
| **AI GameStore** (game1–10) | level complete, death, score    | Button + frame analyses; salient-event classification | Motor cortex (actions), visual cortex (frames)    |
| **Rush Hour**               | piece selected / moved / solved | Button + frame analyses; salient-event classification | Motor + visual; planning (parietal) around solves |
| **Baba Is AI**              | level win / loss                | Button + frame analyses; win-vs-loss classification   | Motor + visual                                    |
| **Crafter**                 |                                 | Button + frame analyses                               | Motor + visual                                    |
| **COOM**                    |                                 | Button + frame analyses                               | Motor + visual                                    |
| **MiniHack**                |                                 | Button + frame analyses                               | Motor + visual                                    |
| **SuperTuxKart**            |                                 | Button + frame analyses                               | Motor + visual                                    |
| **Overcooked**              |                                 | Button + frame analyses                               | Motor + visual                                    |

!!! warning "Games are validated more coarsely than localizers"

    The localizers are designed to isolate one system, so their expectations are
    sharp. The games are rich and naturalistic, so a game report mostly confirms
    that actions and frames produce sensible motor/visual signal. Which salient
    in-game events can be extracted today is still expanding (see the games SOP
    and the DBP study-reader notes).

## How to run neuralreport

The steps below produce and view a report. Anything beyond them (cluster
placement, caching, sharing a report directory) is covered in the
[neuralreport usage guide](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html).

**1. Set up the environment (first time only).** Create an environment and
install neuralreport — Python ≥ 3.12, which also pulls in neuralset and
neuralfetch. Resolving the DBP studies additionally needs the DBP study package
installed; see the
[install guide](https://facebookresearch.github.io/neuroai/dev/neuralreport/install.html#source-preview)
for the authoritative, complete install.

```bash
conda create -n neuralset python=3.12
conda activate neuralset
git clone https://github.com/facebookresearch/neuroai.git
cd neuroai/neuralreport-repo
python -m pip install -r requirements-source.txt .
```

**2. Activate the environment** (each new shell session).

```bash
conda activate neuralset
```

**3. Point it at the data and at an output folder** (once per machine; add to
your shell profile). See the
[environment-variables reference](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html#setup-environment-variables)
for the full list.

```bash
export NEURALSET_STUDY_FOLDER=/path/to/studies            # where the DBP data lives
export NEURALREPORT_OUTPUT_DIR=/path/to/shared/neuralreports  # where reports are written
```

**4. Run the validation** for the modality you want. Use the DBP study name (or
an alias); names are matched case-insensitively.

```bash
# fMRI, a quick check on a few subjects, one report per task:
neuralreport DBP-fMRI --all-event-types --tier light --cluster local

# the MEG / iEEG halves:
neuralreport DBP-MEG  --all-event-types --tier light --cluster local
neuralreport DBP-iEEG --all-event-types --tier light --cluster local
```

| Study | Study Name                | Aliases                    |
| ----- | ------------------------- | -------------------------- |
| fMRI  | `DigitalBrainProjectFmri` | `DBP-fMRI`, `MT_DBP_pilot` |
| MEG   | `DigitalBrainProjectMeg`  | `DBP-MEG`                  |
| iEEG  | `DigitalBrainProjectIeeg` | `DBP-iEEG`                 |

- `--all-event-types` gives **one report per task/event type** (DBP is a
multi-task study). Omit it for a single representative analysis.
- `--tier light` runs on a few subjects for a fast turnaround; `--tier full`
runs all subjects.
- `--cluster local` runs on the current machine (no SLURM needed); use
`--cluster slurm` to submit to a cluster (see `neuralreport --help` for the
partition/account flags).

!!! tip "Check it resolves before a full run"

    Study resolution depends on the DBP study package being installed and the
    data sitting under `NEURALSET_STUDY_FOLDER`. To confirm neuralreport finds
    the study and to preview the routed plan *without* computing anything, add
    `--dry-run` first:

    ```bash
    neuralreport DBP-fMRI --all-event-types --dry-run
    ```

**5. View the reports.** This serves the whole report site (with the device ×
task index) over HTTP:

```bash
neuralreport serve
```

For every option, run `neuralreport --help` (and `neuralreport validate --help`)
or see the
[usage guide › How to run a validation](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html#how-to-run-a-validation).

## Reading a report

A report has an **Overview**, an interactive **Events** browser, the
**Decoding** (fast devices) and/or **Encoding** (fMRI, including brain-surface maps
and a network breakdown) result, per-channel/subject **QC**, **Connectivity**,
and the exact configuration used. The full section list is in the
[usage guide › What's in a report](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html#what-s-in-a-report).

Each analysis also gets a one-word **verdict** you can scan without reading the
plots. The last column lists the **current decision rule** (neuralreport's
defaults, curtailed to the DBP modalities); these are configurable and
provisional (see the note below, and the
[verdict reference](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html#machine-readable-verdict-and-the-neural-report-api)
for the full definitions).

| Verdict | Plain meaning | Current rule (defaults) |
|---|---|---|
| `ok` | Passes — signal is present at a sensible latency | No flag raised: the effect clears the magnitude floor **and** is significant across subjects, with its peak inside the latency band |
| `fail` | Clearly wrong (e.g. below chance): a sign of a real problem | Grand-average score sits below chance by more than the magnitude floor (correlation r < −0.01; classification > 0.02 below chance) |
| `alignment_suspect` | No reliable signal, or inconsistent across subjects — often an event-timing/alignment issue | Effect below the magnitude floor (**r ≤ 0.01**, or **≤ 0.02** above chance for classification), **or** not significant (one-sided across-subject t-test, **α = 0.05**, ≥ 2 subjects), **or** inconsistent (**< 60%** of subjects beat chance) |
| `latency_suspect` | Signal is there but peaks at the wrong time | A healthy peak falls outside the modality's latency band: **fMRI 3–8 s**, **MEG/iEEG 0.1–0.4 s** |
| `leakage_suspect` | Suspiciously high — check for information leaking between train and test | Headline above the leakage band: correlation **r > 0.4** (MEG/iEEG) or **> 0.2** (fMRI), classification **≥ 0.98**; or ≥ **50%** of encoding channels pinned at \|r\| ≥ 0.98 |
| `no_signal_check` | Chance level unknown, so pass/fail can't be judged automatically | No usable chance level for the metric, so the significance/sign checks are skipped |

A healthy DBP recording should read `ok` for its strong positive controls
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

## Learn more

For the tool itself (options, errors, cluster setup), see the
[neuralreport documentation](https://facebookresearch.github.io/neuroai/dev/neuralreport/)
and [source repository](https://github.com/facebookresearch/neuroai/tree/main/neuralreport-repo).
For how a DBP task maps onto events (and which game events are available), see
the [multi-task battery](mtb-instructions.md) and [games](games.md) pages.
