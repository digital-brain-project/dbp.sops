# Naming conventions { #naming }

## BIDS entities

### Site

Each site chooses a 2–4-letter lowercase acronym. It is used in the subject names, the GitLab
group (`site-<acronym>`) and the instrument IDs of the site.

| Institution / team | Shortname | Acronym |
|---|---|---|
| Boston College | bostoncollege | `bc` |
| CEA NeuroSpin | neurospin | `ns` |
| Columbia University | columbia | `cu` |
| Georgia Institute of Technology (Georgia Tech) | gatech | `gat` |
| Hôpital Fondation Adolphe de Rothschild | rothschild | `hfar` |
| Massachusetts General Hospital | mgh | `mgh` |
| University of Geneva | unige | `ug` |
| University of Glasgow | glasgow | `gla` |
| University of Southern California | usc | `usc` |
| Western University | western | `uwo` |

### Subject

Subject will be named: sub-{site-acronym}0x with a 2-zero-padded number.

### Session

- Use incrementing numbers 3-zero-padded `001`
- Failed session: keep incrementing. 
  ** rationale: If a session is completely failed and not to be included in the dataset and we have to repeat it, we keep incrementing for the repeated one as to keep a separated id for the failed session, BIDS do not enforce continuous session ids. For deep-sampling, the session id is just a way to split the data and has not the same meaning as for longitudinal studies. It also accommodates site where the booking system would prevent booking twice with the same subject+session pair.**

For multimodal sites where participants will have fMRI and MEG/iEEG/EEG sessions:

- we can either keep session as numeric `001, and we can identify the core modality from the subfolders (bold, meg, ieeg...).
- or we can prefix the session with the core-modality: eg mri001, meg002, mri003, meg004.

### Tasks

For each task we need to decide a short name (eg. `task-baba`). 

### Run

Runs are incremented for each task, 2-zero-padded: `run-01`, .. `run-nn`

## Naming on the MRI console: ReproIn

Use [reproin-namer](https://npacore.github.io/reproin-namer/) to build the name

In fMRI the pattern is  `func-bold_task-<task_name>_run-<run_id>` ,  eg. `func-bold_task-baba_run-01`.

### Participant name on the console

The participant name (DICOM `PatientName`) must be `sub-<subject>_ses-<session>`, e.g.
`sub-bc01_ses-001`, with the suffix `_pilot` for a pilot session (`sub-bc99_ses-001_pilot`).
[Data indexing](data-indexing.md) reads the subject and session from it: a different name lands
the data in the wrong session.

## Behavioral data:

Task software should output BIDS-valid event files `sub-<sub-id>_ses-<ses-id>_task-<task_name>_run-<run_id>_events.tsv.
These event files, can reference other files in their specific column, relative to the events file path.

A converter will run on this structure, map it to BIDS (copy to the neural data folder `bold`, `ieeg` ...), and handle anonymization of timestamps for all the files copied (eg. an HDF5).

## iEEG/MEG/EEG data

Acquired files should minimally be structured to contain the following entities:
- `sub`
- `ses`
- `task`
- `run`
with a usable separator (eg. `/` as in a separate folder, `_` ... ) between entities.
So a structure where files end-up named as `<sub>/<ses>/01_<task>_<run>.fif` is usable.

## eyetracking data

TODO

## physio data

TODO:
- full-length session recording to be chopped
