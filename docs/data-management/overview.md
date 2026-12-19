# Overview

## Rationale:

- Making good quality and robust data is challenging, even so more with many instruments, on many sites.
- Properly anonymizing data is difficult: it requires strict checks (eg. dates of acquisition (DoAs), or proxy of DoAs can be hidden in file formats, metadata, filesystem).
- Curating data, while the team is busy with dense acquisition schedule, troubleshooting of instruments etc. is often delayed, while doing it continuously can detects errors, help fix these while it is fresh in memory and improve operating procedure. Dense-neuroimaging is not a one-time set-and-go, it must adopt agile strategy to continuously improve methods.
- Properly versioning data and tracking software execution requires an integrated data layer. Tracking also clashes with anonymization when running continuous data curation, we need a data layer that support faking date of commit/records.

## Suggested infrastructure

Each site manages its data with [faire](https://neurofedr8.github.io/faire/), driven by a
machine-actionable Data Management Plan (ma-DMP) built from the
[faire-bids](https://neurofedr8.github.io/faire-bids/) template collection.
Orchestration is central, on the DBP GitLab ([https://dbp.fedr8.org](https://dbp.fedr8.org));
data stays on-site, where the site's GitLab runners process it.

```mermaid
flowchart LR
    inst([scanner, MEG, task PC]) -- faire index --> streams[(sourcedata streams)]
    streams --> rawbids[(raw BIDS)] --> deriv[(derivatives)]
    deriv --> study[[study dataset / release]]
    gitlab{{dbp.fedr8.org}} -. pipelines .-> runners[site runners]
    runners -. read/write .-> streams & rawbids & deriv
```

## Goals of the federated data management infrastructure

- Keep the raw and sensitive data local.
- Keep all data local until they have been reviewed and released.
- Give observability of the data collection process.
- Process the data continuously.
- Enable central support on data curation without access to the data.

## What the site has to do

All the steps are detailed in the [setup](data-management-setup.md).

### Create a data management plan (DMP)

One-time, then editable. It formalizes:

- where the data is going to be stored;
- the streams of data collected (e.g. dicoms, behavior, eyetracking, meg ...) and their instruments;
- the "sample" entities: for a multi-session study, this is subject and session
  (see [naming conventions](naming.md));
- what a typical session contains as streams: *e.g. a multi-session study might collect
  anat-only MRI, fMRI+behavior+eyetracking and MEG+behavior+eyetracking sessions*.

The plan can be edited later, e.g. when your scanner gets upgraded, you collect another type of
stream or session, or you push data to a new repository.

### Initialize the datasets

One-time. From the DMP, `faire init` creates the repositories (self-hosted GitLab for now) with
all the required automation, and the storage that tracks them. With local storage it has to be
run on the site, where the data will be processed.

### Create the runners

One-time per host. The runners can be created several times, in different places; those other
than the `git-only-runner` must be where the URL of the local data storage is accessible.

### Recurrent operations

- **Index the raw data** of each sample (session) as it is acquired, manually or from a data
  receiver: `faire index https://dbp.fedr8.org/digital-brain-project/site-<acronym>/sourcedata/<stream>/<instrument>.git <directory>`
  (see [data indexing](data-indexing.md)).
- **Review the sessions** converted and checked by the pipelines on the GitLab, then merge them
  (see [data curation](data-curation.md) and [quality assessment and control](qa-qc.md); the
  conversion rules and checks are described in the faire-bids
  [conversion and checks](https://neurofedr8.github.io/faire-bids/conversion/) page).
- **Follow the derivatives** (fMRIPrep, ...) that are processed from the merged sessions
  (see [preprocessing](preprocessing.md); the pipelines are described in the faire-bids
  [derivatives](https://neurofedr8.github.io/faire-bids/derivatives/) page).
