# Data management setup { #data-management-setup }

Each site manages its data with [faire](https://github.com/neurofedr8/faire), driven by a
machine-actionable data management plan (ma-DMP) built from the
[faire-bids](https://github.com/neurofedr8/faire-bids) template collection.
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

!!! note "TODO"
    Per-site group layout on [dbp.fedr8.org](https://dbp.fedr8.org) and who holds the site's tokens.

## Prerequisites

On the data steward's machine: [git](https://git-scm.com/),
[git-annex](https://git-annex.branchable.com/install/) and faire:

```sh
uv tool install git+https://github.com/neurofedr8/faire
```

On [dbp.fedr8.org](https://dbp.fedr8.org):

- the site's root group, e.g. `dbp/<site>` (created by an admin);
- a group access token with the `api` scope and the Owner role (`create_runner` scope as well to
  register the runners), exported as `FAIRE_GITLAB_TOKEN`.

## 1. Bootstrap the site's DMP

`faire bootstrap` asks a few questions (streams, instruments, MRI data, session sets,
derivatives, storage, release) and writes a validated first ma-DMP:

```sh
faire bootstrap https://github.com/neurofedr8/faire-bids.git dmp.json --vcs-ref main
```

| Question | DBP answer |
|---|---|
| title, contact | site's DBP data management plan, its data steward |
| streams | those the site collects: MRI DICOMs, MEG/EEG/iEEG, eye tracking, physio, behavior |
| instruments | `<instrument id>@<site>`; for MRI, `ManufacturerModelName` + `DeviceSerialNumber` (e.g. `Prisma166193@BC`) |
| session sets | streams acquired together, e.g. `dicoms+beh`, `ephys+beh`, `beh` |
| local storage | site RIA store, e.g. `ria+file:///data/faire-ria-store` |
| sensitive storage | a second RIA store, for streams and undefaced images |
| public release URL | empty for now |

Answers are kept in `dmp.answers.yml`; rerun the same command to resume. Then edit `dmp.json`
(replace any `TODO` / `example.org` value) and check it:

```sh
faire validate dmp.json
```

`madmp-dbp-bc.json` in faire-bids is the DBP plan of Boston College, a reference for other sites.

!!! note "TODO"
    Where the site DMPs are versioned, and the DBP-wide answers (site codes, session sets, derivatives).

## 2. Initialize the site's datasets

`faire init` creates one GitLab project per dataset of the plan (streams, raw BIDS,
derivatives, study dataset) under the site group, with protected branches and CI:

```sh
export FAIRE_GITLAB_TOKEN=<token>
faire init dmp.json --platform gitlab --platform-url https://dbp.fedr8.org \
    --group dbp/<site> --workdir ./<site>-faire --dry-run
```

Remove `--dry-run` once the report looks right. After editing `dmp.json`, run `faire init`
again to reconcile the projects with the plan.

Set the CI/CD variables on the site group (*Settings > CI/CD > Variables*):

| Variable | Value |
|---|---|
| `FAIRE_GITLAB_TOKEN` | the access token, masked |
| `FAIRE_IMAGE` | `ghcr.io/neurofedr8/faire-bids:latest` |
| `FS_LICENSE` | type **File**, the [FreeSurfer license](https://surfer.nmr.mgh.harvard.edu/registration.html) |

## 3. Deploy the site runners

The runners do all the work on data, so they run on-site, next to the storage.
`faire runners` renders a Docker Compose deployment for one host and registers its runners in
the site group:

```sh
export FAIRE_GITLAB_TOKEN=<group access token>
faire runners https://github.com/neurofedr8/faire-bids.git /srv/faire-runners --vcs-ref main \
    --platform gitlab --platform-url https://dbp.fedr8.org --group dbp/<site>
cd /srv/faire-runners && docker compose up -d
```

It asks which roles the host serves, and the paths of the stores:

| Runner tag | Runs | Reaches |
|---|---|---|
| `git-only-runner` | faire's git jobs, validators, protocol checks | git only |
| `faire-runner` | sync, release, verify | both stores |
| `sensitive-runner` | conversion to BIDS, defacing | both stores |
| `preproc-runner` | derivatives (fMRIPrep, sMRIPrep, MRIQC, ...) | open store only |
| `cache-runner` | local container cache | cache store, read-write |

A single host may serve every role. Processing runners need Apptainer (privileged containers).

!!! warning
    `/srv/faire-runners` holds the runner tokens: keep it out of git, readable by its owner only.
    Whoever reaches the Docker socket controls the host; give `sensitive-runner` a host of its
    own when possible.

See the faire-bids [platform setup](https://github.com/neurofedr8/faire-bids/blob/main/docs/setup.md)
for details on storage and runners.
