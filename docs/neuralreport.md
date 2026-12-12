# Neural data validation (neuralreport) { #neuralreport }

!!! note "Neuralreport documentation"

    The authoritative, technical documentation is the
    [neuralreport documentation site](https://facebookresearch.github.io/neuroai/dev/neuralreport/)
    (and the [source repository](https://github.com/facebookresearch/neuroai/tree/main/neuralreport-repo)
    plus `neuralreport --help`). This page points to the relevant sections
    rather than repeating them.

## Overview

Neuralreport is the tool we use to *validate* each DBP dataset. For a given
study and modality it runs an automated, end-to-end check that meaningful
brain signal can be read out of each task, and writes a browsable HTML
report with the result.

The report answers four practical questions:

1. Does a complete analysis pipeline run end-to-end on this dataset (raw
   recording → task events → neural signal → features → model → time-resolved
   scores)?
2. Can a simple model **decode** the task events from the brain data, at a
   sensible time course?
3. Does **encoding** reproduce the expected spatial pattern — is the
   stimulus-driven signal concentrated in the channels or brain regions where
   it should be?
4. Do per-subject and per-channel quality indicators look reasonable (bad
   channels, dropped subjects, class balance)?

A green report means the data is analyzable and well-aligned. Before any
complex downstream analysis, this is a gate that all DBP recordings should pass,
and the executive board uses it as one input when screening collected data for
quality.

The report is deliberately light and uniform — a quick sanity check run the
*same* way for every recording, which keeps reports comparable and data
volumes manageable. It is not a replacement for publication-ready analysis.

!!! info "Choices that keep it fast and light"

    Several modeling choices trade resolution for speed and comparability:

    - **fMRI** is reduced to parcel-level signals (Schaefer-2018, 1000 parcels
      — then projected back onto the `fsaverage5` surface for display only)
      rather than analyzed at full surface or voxel resolution.
    - **Neural recordings and stimulus-derived features** are temporally
      downsampled to modest sampling rates.

    More comprehensive analyses — a full `fsaverage5` surface, or other modeling
    choices — can be run optionally with custom configs that override these
    [default parameters](https://github.com/facebookresearch/neuroai/blob/main/neuralset-repo/neuralset/presets/presets.yaml).

## Why run neuralreport

- **Catch problems early.** Detect misaligned events, the wrong trigger channel, swapped condition labels, dead channels, empty/sparse events, etc.
- **Keep the cohort uniform.** Every DBP task × modality gets the *same* check, which allows side-by-side comparisons to detect site- or version-specific differences (e.g. a task that stopped logging a field).
- **A central hub for validation results.** All reports are collected into a single browsable site, indexed by device × task, so everyone can see at a glance what has been collected and what passes.

!!! note "Neuralreport does not replace QC"

    It complements — and does not replace — lab QC of the data itself, such
    as surfaces, registration, motion, SNR/tSNR, and artifact checks. See
    [preprocessing](preprocessing.md) and
    [quality assessment and control](qa-qc.md).

## How neuralreport analyzes data

### By recording modality

Neuralreport adapts the analysis to each neural recording:

| Neural Recording | How neuralreport analyzes it | Input |
|---|---|---|
| **fMRI** | parcel-level encoding (Schaefer-2018, 1000 cortical parcels) over a ~0–12 s window; decoding for some stimulus types | data [preprocessed](preprocessing.md) in advance by user |
| **MEG** | time-resolved decoding at precise latencies; encoding for some stimulus types | BIDS-formatted data (sensor space); neuralreport applies preprocessing* (default band-pass 0.1–40 Hz + 50/60 Hz notch) |
| **iEEG** | time-resolved decoding at precise latencies; encoding for some stimulus types | BIDS-formatted data; neuralreport applies preprocessing* (default band-pass 0.1–100 Hz + 50/60 Hz notch) |

\*Defaults (filters, notch, resampling, scaling) are set in neuralset's shared
preset config,
[`presets.yaml`](https://github.com/facebookresearch/neuroai/blob/main/neuralset-repo/neuralset/presets/presets.yaml).

### Encoding vs decoding

Neuralreport runs two complementary checks, and which one(s) apply to a task
depends on both the neural recording and the stimulus modality:

- **Decoding** reads the stimulus or participant actions *out of* the brain
  signal (e.g. which condition was shown, which button was pressed).
- **Encoding** predicts the *brain signal* from a model of the stimulus (e.g. an
  image or word embedding); this is what produces the spatial maps of where the
  model *predicts* signal — brain-surface maps for fMRI, scalp topomaps for MEG,
  electrode maps for iEEG — not an activation contrast.

Rich, continuous stimuli (images, words, sentences, video, sound) are analyzed
both with en/de-coding on all three modalities. Simple condition labels (a
task condition or a button press) are decoded. The analysis time windows are
adapted to the recording modality — fMRI over a slow ~0–12 s hemodynamic window,
MEG and iEEG at fast, precise latencies.

### By event type

DBP recordings carry multiple kinds of events. Neuralreport looks at the events and
automatically chooses an appropriate analysis for each. The table below is
the reference for what analysis each kind of event produces and a description of
what results might look like.

!!! note "An initial setup we expect to refine"

    The analyses and expectations on this page are a starting point. We
    expect to refine and adapt them once real DBP data arrives — in
    particular, we anticipate changes to better handle the video-game data.

| Event type | What it marks in DBP | Analysis | What a good result might roughly look like |
|---|---|---|---|
| **Stimulus** | A task condition or a salient in-game event (e.g. MTB `grid_hard`, `tower_stability`; game `level_complete`, `win`/`lose`) | Classify the condition from the brain signal (decoding; balanced accuracy vs chance = 1/number of conditions) | Above-chance separation of conditions, peaking at a sensible latency; the task's expected brain system lights up |
| **Action** | A gamepad / button-box press (which button, when) | Classify which button was pressed (decoding) | Clear signal over motor cortex, lateralized left/right |
| **Text** | Words/sentences in Reading and the Theory-of-Mind stories | Embed each word (language model), then encode and decode it against the brain signal | Signal over the language network; sentences richer than nonwords |
| **Video** | The Short-movie and Knot (action-observation) clips, and rendered game frames | Embed each frame (image model), then encode and decode it | Strong visual-cortex signal |
| **Audio** | Task/game sound (when captured) | A spectro-temporal (lag-scanning) model of the sound, encoded and decoded against the ongoing signal | Signal over auditory cortex |

!!! note "Neuralreport picks the analysis from the events"

    You do not need to configure the analysis per task. Neuralreport inspects
    the events and routes each to the analysis above (this is *auto-routing*;
    see the
    [usage guide › Auto-routing](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html#auto-routing-a-config)).
    The report always prints the exact analysis it ran.

## What we validate in DBP (First Wave)

The First Wave of DBP data collection includes a battery of cognitive
tasks (fMRI) and a set of games. The tables below list what is collected
in this wave; task durations are approximate fMRI scan time.

### Tasks

| Task | Runs × duration (fMRI) |
|---|---|
| **MTB – Set A** | 8 runs × ~9.5 min (≈ 77 min) |
| **Retinotopy** | 6 runs × 5 min (30 min) |
| **ARC** (Abstraction & Reasoning Corpus) | 8 runs × 7 min (56 min) |
| **Wisconsin card sorting** | 6 runs × 7 min (42 min) |
| **Verbal card sorting** | 6 runs × 7 min (42 min) |
| **Syllogisms** | 8 runs × 7 min (56 min) |

MTB localizers are analyzed per event (see the per-event breakdown above);
Neuralreport coverage of the other cognitive tasks is still being added.

### Games

Every game is checked the same way — button presses (Action) and rendered
frames (Video), plus any salient in-game events (Stimulus) that are
logged.

| Game | Salient events logged (if any) |
|---|---|
| **Rush Hour** | select / move / blocked / solve |
| **Baba Is Auto** | win / lose |
| **VizDoom** | none extracted yet |
| **LiquidSort** (`game1`) | level complete, pour move, undo |
| **Jetpack** (`game4`) | death, coin |
| **TankShooter** (`game7`) | win / lose, enemy killed, pickup |
| **BubblePop** (`game8`) | level clear, shot fired, bubble pop |

## When and who runs it

Validation is initially run by a central team, and will likely shift to the
sites over time. A site can run it as soon as its data is
BIDS-formatted (and preprocessed, for fMRI).

- **Run it repeatedly as subjects are added.** Re-runs are cheap — results are cached, so only the newly added data is computed.
- **Step up to the full tier when preparing a submission.** A one-off `--tier full` run with the flag `--all-event-types` will generate the full report for comprehensive review.

The executive committee reviews the report as one input when determining
whether the data meets quality standards.

## How Neuralreport reads a study { #reading-studies }

Neuralreport always runs a study by a **registered name**, never a bare folder
path. A study is a small definition that names the dataset and points neuralfetch
(the suite's BIDS reader) at it. With the public neuralreport release you
register this study yourself — a few lines of code — and for a well-formed BIDS
dataset it contains no reading logic: neuralfetch discovers the recordings and
parses the `_events.tsv` files automatically.

The BIDS readers are an optional extra — install them with
`pip install 'neuralfetch[bids]'`. Then subclass the base for your modality
(`BidsFmri`, `BidsMeg`, or `BidsIeeg`), give it a name, and say where the data
lives:

```python
from neuralfetch import bids

class MyDbpFmri(bids.BidsFmri):
    def _download(self, overwrite: bool = False) -> None:
        raise NotImplementedError(
            "Place the BIDS dataset under NEURALSET_STUDY_FOLDER/MyDbpFmri/"
        )
```

Import that module before running (or put it where neuralreport discovers
studies), then run it by name: `neuralreport MyDbpFmri …`. You add code to the
class only if automatic reading fails — a non-standard layout, study-specific
events, or a custom label vocabulary — by overriding `_bids_root()` or
`_load_timeline_events()`. See
[neuralfetch › how to add a study](https://github.com/facebookresearch/neuroai/tree/main/neuralfetch-repo#bids-study-bases)
for the full reference.

!!! note "The DBP-* names are the project's own studies"

    The `DigitalBrainProject*` / `DBP-*` names in step 4 are the studies the DBP
    team maintains (the fMRI cognitive tasks read as standard BIDS; the games
    rely on custom gameplay-event parsing the generic BIDS base does not
    provide). They resolve only if those studies are present in your
    neuralreport install; on the public release, register your own study as
    above.

## How to run neuralreport

The steps below produce and view a report. Anything beyond them (cluster setup,
caching, sharing a report directory) is covered in the
[neuralreport usage guide](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html).

**1. Set up the environment (first time only).** Create an environment and
install neuralreport — Python ≥ 3.12, which also pulls in
[neuralset](https://github.com/facebookresearch/neuroai/tree/main/neuralset-repo)
(the neuroimaging data-pipeline and feature-extraction toolkit) and
[neuralfetch](https://github.com/facebookresearch/neuroai/tree/main/neuralfetch-repo)
(BIDS loading/export and dataset download, built on neuralset). See the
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

**4. Run the validation** for the modality you want, passing the study name you
registered (step above); names are matched case-insensitively. Neuralreport reads
that study's data from `NEURALSET_STUDY_FOLDER` (set in step 3, or
`--study-folder`). The commands below use the example names from that step
(`MyDbpFmri`, and `MyDbpMeg` / `MyDbpIeeg` for the other modalities) — swap in
whatever you called your studies (see
[How Neuralreport reads a study](#reading-studies) above).

```bash
# fMRI, a quick check on a few subjects, one report per task:
neuralreport MyDbpFmri --all-event-types --tier light --cluster local

# the MEG / iEEG halves:
neuralreport MyDbpMeg  --all-event-types --tier light --cluster local
neuralreport MyDbpIeeg --all-event-types --tier light --cluster local
```

For reference, the project's own study names (which resolve only where those
studies are installed):

| Study | Study Name | Aliases |
|---|---|---|
| fMRI | `DigitalBrainProjectFmri` | `DBP-fMRI`, `MT_DBP_pilot` |
| MEG | `DigitalBrainProjectMeg` | `DBP-MEG` |
| iEEG | `DigitalBrainProjectIeeg` | `DBP-iEEG` |

- `--all-event-types` gives one report per task/event type (DBP is a multi-task study). Omit it to produce a single representative analysis.
- `--tier light` runs on a few subjects for a fast turnaround; `--tier full` runs all subjects.
- `--cluster local` runs on the current machine (no SLURM needed); use `--cluster slurm` to submit to a cluster (see `neuralreport --help` for the partition/account flags).

!!! tip "Check it resolves before a full run"

    Add `--dry-run` to resolve the study and preview the routed plan *without*
    computing anything — a quick way to confirm neuralreport finds your
    registered study and that its data is valid BIDS under
    `NEURALSET_STUDY_FOLDER`:

    ```bash
    neuralreport MyDbpFmri --all-event-types --dry-run
    ```

**5. View the reports.** This serves the whole report site (with the device ×
task index) over HTTP:

```bash
neuralreport serve
```

For every option, run `neuralreport --help` (and `neuralreport validate --help`)
or see the
[usage guide › How to run a validation](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html#how-to-run-a-validation).

## Interpreting a report

A report has an Overview, an interactive Events browser, the
Decoding (fast devices) and/or Encoding (fMRI, including brain-surface maps
and a network breakdown) result, per-channel/subject QC, Connectivity,
and the exact configuration used. The full section list is in the
[usage guide › What's in a report](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html#what-s-in-a-report).

**How the scores are computed.** Each analysis fits a regularized linear model
(ridge regression, or a ridge classifier for categorical labels; the
regularization strength is tuned by internal cross-validation). Scores come from
held-out data — the cross-validation holds out whole recordings (grouped
folds), so a model is never tested on a recording it was trained on, which is
what the `leakage_suspect` check guards against. Significance is assessed
across subjects (a one-sided test), with the group effect read at a
leave-one-subject-out peak so the peak is not cherry-picked from the same
data. Encoding and feature-decoding are scored by Pearson correlation;
condition/button classification by balanced accuracy vs chance.

Each analysis also gets a one-word verdict for quick review without reading
the full report. The exact thresholds behind each verdict (magnitude floors,
significance, latency bands, leakage limits) are neuralreport's configurable
defaults — see the
[verdict reference](https://facebookresearch.github.io/neuroai/dev/neuralreport/usage.html#machine-readable-verdict-and-the-neural-report-api)
for the current rules.

| Verdict | What it means |
|---|---|
| `ok` | Signal is present at a sensible latency — no flag raised |
| `fail` | Reliably below chance — a sign error (correlation flipped) or a classifier worse than random; usually a concrete problem like swapped labels or mispaired events/runs |
| `alignment_suspect` | No reliable signal, or inconsistent across subjects — often an event-timing/alignment issue |
| `latency_suspect` | Signal is there, but peaks at the wrong time |
| `leakage_suspect` | Suspiciously high — check for information leaking between train and test |
| `no_signal_check` | Chance level unknown, so pass/fail can't be judged automatically |

A healthy DBP recording should read `ok` for its strong positive controls
(movie/visual, motor, reading). An `alignment_suspect` on a task you expect to
work is the usual first sign of an events/trigger problem worth chasing.

### If a check flags

A flag is a prompt to look, not a verdict on the data itself. Some pointers:

- **Look for *systematic* flags.** A verdict raised across a whole subject or a whole task is more informative than an isolated one.
- `no_signal_check` means the data did not make it through the analysis pipeline — open the run log and check where it broke down.
- **Other flags** can reflect event misalignment (e.g. wrong onset timing or trigger channel), data-QC issues, expected individual variability, or consequences of the task design — weigh them against the report plots and the site's QC rather than acting on the one-word verdict alone.

!!! warning "Verdicts and expectations are under active development"

    The verdicts and the per-task expectations above are provisional — they
    will be refined once we have the first batch of real DBP data and can see
    what "normal" looks like for each task, modality, and site. Until then, treat
    a verdict (and the expected-region notes) as a prompt to look more closely,
    not an automatic sign that something is wrong.

    How literally to take a result depends on the check: a `fail` or
    `alignment_suspect` on a strong positive control (movie/visual, motor,
    reading) is worth taking seriously straight away, whereas a weak or
    off-latency result on a subtle contrast or a game may be noisy and
    signal where to focus development to tune the checks. When in doubt, open
    the report and look at the plots rather than acting on the one-word verdict
    alone — and flag surprising results so we can calibrate the thresholds.

## Learn more

For the tool itself (options, errors, cluster setup), see the
[neuralreport documentation](https://facebookresearch.github.io/neuroai/dev/neuralreport/)
and [source repository](https://github.com/facebookresearch/neuroai/tree/main/neuralreport-repo).
For how a DBP task maps onto events (and which game events are available), see
the [multi-task battery](mtb-instructions.md) and [games](games.md) pages.
