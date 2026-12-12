# Quality Assessment and Control { #qa-qc }

Quality control is part of the [curation](data-curation.md) workflow: every session is checked by
the CI pipeline of its `convert/<sample>` branch on [dbp.fedr8.org](https://dbp.fedr8.org), and
a person reviews the results before the session is merged. Blocking checks must pass before the
manual `merge` job is offered. The checks are defined by the faire-bids templates (see the
[template documentation](https://neurofedr8.github.io/faire-bids/)); tool versions below are
those pinned in the current templates.

```mermaid
flowchart LR
    idx[indexed session] --> conv[conversion + defacing]
    conv --> bv[bids-validator]
    bv --> bvf[bids-validator-full]
    conv --> fb[forbids]
    conv -.-> qc[MRIQC preview]
    bv & bvf & fb --> comp[completeness]
    comp & qc --> rev[human review]
    rev --> merge[faire merge]
```

## Automated checks

| Check | Dataset | Level | What it tests |
|---|---|---|---|
| `completeness` | raw BIDS | blocking | every stream of the session is indexed (see below) |
| `bids-validator` | raw BIDS and all derivatives | blocking (advisory for `qsirecon`) | BIDS compliance of the git-tracked part: file names, sidecars, `dataset_description.json`; NIfTI headers are not read |
| `bids-validator-full` | raw BIDS | blocking | second pass, after the first one passed: fetches the annexed content (events, scans, NIfTI headers) and validates it; events needed by functional data must be present |
| `forbids` | raw BIDS (DICOM and ephys streams) | blocking | protocol compliance of the session against the configuration learned from pilots |

`bids-validator` (v3.0.1) is also run at the `release` stage, so a release cannot be published
with an invalid dataset. Some codes are relaxed in `.faire/bids-validator*.json` of the raw
BIDS dataset (for instance missing `scans.tsv` columns and a missing `Units` sidecar key, which
only warn).

### Completeness

A session is complete when its streams match one of the plan's `session_sets`, e.g. `dicoms+beh`
or `ephys+beh`. The check fails while a stream is pending and lists what each candidate set
lacks. If a stream was not acquired, a reviewer marks it with the manual `mark-missing-<stream>`
job of the session pipeline (`faire mark <stream>=missing`).

### Protocol compliance (forbids)

[forbids](https://github.com/UNFmontreal/forbids) checks the sidecars of the session (anat,
func, dwi, swi, fmap, eeg and meg) against the expected series and acquisition parameters of
the scanner. The expected values are learned from pilot sessions:

1. a pilot session (`_pilot` in the item name, or `use-as-pilot` on a first regular session of a
   new scanner) is merged into the `pilot` branch;
2. `forbids init` runs and faire proposes the configuration `.forbids/` to `base` as a draft
   merge request;
3. edit it there (tolerances, optional series) and merge; later proposals keep the edits;
4. from then on every session is validated against it. The check is not planned before the
   configuration is merged, and is advisory on pilot sessions.

The reference protocols are those of [MRI sequence](../acquisition-mri.md).

## Image quality (MRIQC)

For MRI sessions, the `derivatives/mriqc` dataset is a *preview*: it processes a session as
soon as it settles in `rawbids`, so its reports are available during the review. It computes the
image quality metrics (MRIQC 24.0.2) and an HTML report per session, linked in the merge
request. It merges only after the raw BIDS session did, and triggers nothing downstream.

## Human review

Automated checks do not replace the review of the session merge request:

- [ ] blocking checks passed, warnings are understood;
- [ ] MRIQC report: motion, artifacts, SNR, no unusable run;
- [ ] defacing report of the anatomical images: face removed, brain intact;
- [ ] session content matches the acquisition notes (runs, tasks, events);
- [ ] approve the merge request (not the faire token user), then run `merge`.

Derivative sessions (fMRIPrep, sMRIPrep, ...) are reviewed the same way, see
[Preprocessing](preprocessing.md).

!!! note "TODO"
    Acceptance thresholds (motion, MRIQC metrics), how rejected runs are annotated, and
    QC for ephys, eye-tracking and behavioral streams beyond BIDS validation.
