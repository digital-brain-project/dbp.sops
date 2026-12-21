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

-   :material-file-document-check-outline:{ .lg .middle } **Data management plan (DMP)**

    ---

    Funders and open-science policies require a structured DMP. Here it is
    machine-actionable: it drives the infrastructure and documents where the data flows over
    its lifecycle.

</div>

## Suggested infrastructure

```mermaid
flowchart TB
    subgraph Hub["☁️ Hub"]
        gitlab["🦊 GitLab<br/>• private git repos<br/>• QC & preproc reports<br/>• pipelining"]
        compute_hub["⚙️ light compute<br/>• metadata jobs"]
    end

    subgraph Site1["🏢 Site 1"]
        instrument1["🧲〰️ Instruments<br/>(e.g. MRI)"]
        compute1["⚙️ compute / indexer *"]
        storage1[("🖥️ storage<br/>(e.g. S3 🪣)")]
    end

    subgraph Site2["🏢 Site n"]
        instrument2["🧠〰️ Instruments<br/>(e.g. iEEG)"]
        compute2["⚙️ compute / indexer *"]
        storage2[("🖥️ storage<br/>(e.g. POSIX 💾)")]
    end

    subgraph public["☁️ Public repositories"]
        openneuro["OpenNeuro / other"]
        github["GitHub"]
    end

    instrument1 ==>|"index"| compute1
    instrument2 ==>|"index"| compute2
    compute1 ==>|"data"| storage1
    compute2 ==>|"data"| storage2
    compute1 & compute2 ==>|"get jobs, push repos"| gitlab
    compute_hub ==>|"get jobs, push repos"| gitlab
    compute1 & compute2 -.->|"release data"| openneuro
    gitlab -.->|"release repo"| github
    github ~~~ openneuro

    classDef box fill:#ffffff,stroke:#7f9aa3,stroke-width:1px,color:#1f2d33
    classDef site fill:#dcedf1,stroke:#4c95a6,stroke-width:2px,color:#1f2d33
    class instrument1,instrument2,storage1,storage2,compute1,compute2,compute_hub,openneuro,github box
    class Site1,Site2 site

    style Hub fill:#fbe6dc,stroke:#e6967a,stroke-width:2px,color:#1f2d33
    style gitlab fill:#f6cdbb,stroke:#c9714f,stroke-width:2px,color:#1f2d33
    style public fill:#dff0e3,stroke:#5aa56e,stroke-width:2px,color:#1f2d33

    linkStyle default stroke:#5b6b73,stroke-width:4px
    linkStyle 7,8,9 stroke:#2e8b57,stroke-width:4px
    linkStyle 10 stroke:transparent,stroke-width:0px,fill:none
```

- **Index**: the data of the instruments is indexed locally, manually or triggered by a
  site-specific data receiver, schedule or hook. The content goes to the site's configured storage and the git
  structure to the hub.
- **Orchestrate**: the hub orchestrates the conversion and curation pipelines.
  Light jobs that don't require data can run on central infrastructure.
- **Run**: runners deployed on-site get their jobs from the hub. They fetch the local data, run a
  container, write the output to the local storage and update the git repositories on the hub,
  which triggers the next pipeline steps.
- **Release**: when the release stage is triggered on the hub, the data is transferred from the
  local storage to the external repositories defined in the DMP (with private/embargoed or public access).

## What the site has to do

All the steps are detailed in the [setup](data-management-setup.md).

### Create a data management plan (DMP)

One-time, then editable. It formalizes:

- where the data is stored at each stage of the study lifecycle;
- the streams of data collected (e.g. dicoms, behavior, eyetracking, meg ...) and their instruments;
- the "sample" entities: for a multi-session study, this is `subject` and `session`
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
