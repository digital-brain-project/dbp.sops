# Preprocessing { #preprocessing }

Preprocessing is run by faire in CI, on the site's `preproc-runner`, and nothing is run by hand.
Each pipeline is a derivative dataset of the study, created from a
[faire-bids](https://neurofedr8.github.io/faire-bids/) template and recorded in the site's
ma-DMP (see [Setup](data-management-setup.md)). Tools run as pinned containers
([ReproNim containers](https://github.com/ReproNim/containers), release `1.20260903.0`), and every
call is recorded in the git history with `datalad run`.

## Principles

- **One session at a time**: a merge of a session into the raw BIDS `dev` branch opens a
  `convert/<sample>` branch and draft merge request in each derivative; they merge without
  touching each other's files. sMRIPrep and QSIPrep use a *session-wise* anatomical
  reference; fMRIPrep uses the first session of the subject.
- **Defaced data only**: derivatives read the raw BIDS dataset, where anatomical images were
  defaced at conversion. Undefaced images stay in the sensitive store, out of reach of
  `preproc-runner`.
- **Reviewed like raw data**: each derivative session passes `bids-validator` and is approved by
  a person before `faire merge` (see [QA/QC](qa-qc.md)).
- **Layout**: raw BIDS at `rawbids`, derivatives at `derivatives/<name>`, each with the
  BIDS-Derivatives `SourceDatasets` pointing to its sources.

## MRI pipelines

```mermaid
flowchart TD
    raw[(rawbids)] --> mriqc[MRIQC<br/>preview]
    raw --> smriprep[sMRIPrep<br/>anat]
    raw --> fmriprep[fMRIPrep<br/>func]
    raw --> qsiprep[QSIPrep<br/>dwi]
    qsiprep --> qsirecon[QSIRecon]
    smriprep -. FreeSurfer .-> qsirecon
```

| Dataset | Tool (version) | Input | Output | Check |
|---|---|---|---|---|
| `mriqc` | MRIQC 24.0.2 | all NIfTI of the session | image quality metrics and HTML report | blocking validator; preview |
| `smriprep` | sMRIPrep, from fMRIPrep 25.2.5 `--anat-only` | `anat` (T1w) | brain extraction, tissue segmentation, spatial normalization, FreeSurfer surfaces, report | blocking validator |
| `fmriprep` | fMRIPrep 25.2.5 | `anat` and `func` (BOLD) | preprocessed BOLD (motion, distortion, slice timing, resampling to template space), confounds, report | blocking validator |
| `qsiprep` | QSIPrep 26.0.0 | `dwi` | denoised, motion/distortion-corrected DWI at 2 mm isotropic (`output_resolution`), report | blocking validator |
| `qsirecon` | QSIRecon 26.0.0 | `qsiprep` + FreeSurfer of `smriprep` | tractography and microstructure (default spec `mrtrix_multishell_msmt_ACT-hsvs`) | advisory validator |

Which derivatives a site runs depends on the MRI data in its plan (`anat`, `func`, `dwi`);
bootstrap proposes them. Details specific to the DBP acquisitions (3T and 7T, multiband BOLD)
are in [MRI sequence](../acquisition-mri.md).

Notes on specific pipelines:

- **fMRIPrep** runs with `--level resampling` and `--subject-anatomical-reference first-lex`:
  the anatomical reference of a subject is its first session (lexicographic order), which the
  other sessions share.
- **sMRIPrep** is fMRIPrep's `--anat-only`, at the same version, so that fMRIPrep can reuse its
  outputs. FreeSurfer outputs are kept in `sourcedata/freesurfer` of the dataset.
- **FreeSurfer license**: the CI variable `FS_LICENSE` (type *File*) on the site group.
- **QSIRecon** needs QSIPrep and sMRIPrep; its reconstruction spec is a template answer.

## Other modalities

MEG, EEG and iEEG are converted to BIDS with MNE-BIDS and checked as raw data; no derivative
pipeline is set up for them yet. The ephys sessions' anatomical MRI (DICOM-only session) is
processed by sMRIPrep, for source localization.

!!! note "TODO"
    Preprocessing of MEG/EEG/iEEG, eye-tracking and physiological data; extra derivatives
    (e.g. MRS, retinotopy) and analysis-level outputs; DBP-wide choices for template spaces
    and output resolution.

## Changing a pipeline

Tool versions and options are set per dataset in `.datalad/config` on its `base` branch; the
`update` task carries them to the open sessions. Do not edit them per site: propose the change
in the faire-bids templates, bump the version pinned in each site's `dmp.json`, and run
`faire init` again.
