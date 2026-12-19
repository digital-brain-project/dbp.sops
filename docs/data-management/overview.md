# Overview

## Rationale

<div class="grid cards" markdown>

-   :material-domain:{ .lg .middle } **Sensitive data stay local**

    ---

    Raw data from the instruments cannot leave the site. De-identified data often have to stay
    local too, until legal clearance for an external transfer. A federated
    solution gives central observability of the data collection without access to the data.

-   :material-lock-question:{ .lg .middle } **"As open as possible, as closed as necessary"**

    ---

    When the data cannot be shared publicly, in whole or in part, rich non-identifiable
    metadata can still be shared at the file level.

-   :material-incognito:{ .lg .middle } **Anonymization**

    ---

    Acquisition dates, or proxies for them, can hide in file formats, metadata and filesystem
    timestamps. Removing them takes strict, automated checks.

-   :material-check-decagram:{ .lg .middle } **Quality at scale**

    ---

    Keeping data quality high and consistent is hard with many instruments on many sites.

-   :material-sync:{ .lg .middle } **Continuous curation**

    ---

    Curation falls behind when the team is busy acquiring and troubleshooting. Doing it
    continuously catches errors while they are fresh in memory and improves the procedures:
    dense neuroimaging is not "set and forget".

-   :material-source-branch:{ .lg .middle } **Versioning and provenance**

    ---

    Versioning data and recording which software produced what needs an integrated data layer.
    As tracking can reveal acquisition dates, this layer must also fake commit dates.

-   :material-file-document-check-outline:{ .lg .middle } **Data management plan**

    ---

    Funders and open-science policies require a structured data management plan. Here it is
    machine-actionable: it drives the infrastructure and documents where the data flows over
    its lifecycle.

</div>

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
    rawbids & deriv --> repo[(external repository)]
```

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
