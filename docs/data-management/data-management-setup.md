# Data management setup { #data-management-setup }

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

## Prerequisites

### Data host

Data management runs on a **data host** at the site, which holds the data stores and runs the
runners. It needs:

- Linux with [git](https://git-scm.com/), [git-annex](https://git-annex.branchable.com/install/),
  [Docker](https://docs.docker.com/engine/install/) with Compose, and Apptainer (used by the
  runners, in privileged containers);
- faire, installed with `uv tool install git+https://github.com/neurofedr8/faire`;
- storage space for the two stores described in [step 1](#1-bootstrap-the-sites-dmp); that storage need to be persistent, redundant and ideally backed-up.
- network access to [dbp.fedr8.org](https://dbp.fedr8.org) and, for the release,
  huggingface.co, and to the instruments (or their receivers, see [indexing](data-indexing.md)).

With local stores (`ria+file://`), `faire init`, `faire index` and the runners must all be deployed on
this host. With `ria+ssh://` stores runners can be deployed on different machines that have
non-interactive (key-based) SSH access to the stores.

### Accounts and tokens

On [dbp.fedr8.org](https://dbp.fedr8.org):

- the site's root group, `digital-brain-project/<site>` (created by an admin);
- a group access token with the `api` scope and the Owner role (`create_runner` scope as well to
  register the runners), exported as `FAIRE_GITLAB_TOKEN`.

On [Hugging Face](https://huggingface.co), a token with write access to the
`digital-brain-project` organization, **with the right to create repositories**, exported as
`HF_TOKEN` when running `faire init`: init creates the (private) release repositories. The CI
needs another token for pushing only (see [step 2](#2-initialize-the-sites-datasets)).

## 1. Bootstrap the site's DMP

`faire bootstrap` asks a few questions (streams, instruments, MRI data, session sets,
derivatives, storage, release) and writes a validated first ma-DMP:

```sh
faire bootstrap https://github.com/neurofedr8/faire-bids.git dmp.json
```

or alternatively with apptainer:

```sh
apptainer run docker://ghcr.io/neurofedr8/faire:latest https://github.com/neurofedr8/faire-bids.git dmp.json
```

| Question | DBP answer |
|---|---|
| title, contact | site's DBP data management plan, its data steward |
| streams | those the site collects: MRI DICOMs, MEG/EEG/iEEG, eye tracking, physio, behavior |
| instruments | `<instrument id>@<site>`; for MRI, `ManufacturerModelName` + `DeviceSerialNumber` (e.g. `Prisma166193@BC`) |
| session sets | streams acquired together, e.g. `dicoms+beh`, `ephys+beh`, `beh` |
| local storage | the *open* store: all content except the sensitive one, read by all runners, e.g. `ria+file:///data/dbp-store` or `ria+ssh://hostname.local/data/dbp-store` |
| sensitive storage | a second, separate RIA store for the streams (raw recordings) and undefaced images, only reached by the sensitive and faire runners, e.g. `ria+file:///data/dbp-store-sensitive` or `ria+ssh://hostname.local/data/dbp-store-sensitive` |
| public release URL | `https://huggingface.co/datasets/digital-brain-project/<site>.{dataset_id}`, with `<site>` the short site acronym; type `{dataset_id}` literally, faire replaces it by each dataset's name (`bids`, `fmriprep`, ...) |

A *RIA store* is a plain directory (`ria+file://`) or a directory reachable over SSH
(`ria+ssh://`) in which DataLad keeps the annexed content. Keeping undefaced images in a second
store lets the runners that process derivatives work on defaced data only.

#### Finding the instrument ID of an MRI scanner

The instrument ID must be exactly what `faire index` derives from the DICOM headers
(`ManufacturerModelName` + `DeviceSerialNumber`, keeping only letters, digits and `-`), otherwise
the items are refused. Read it from any DICOM file of the scanner:

```sh
uv run --with pydicom python - /path/to/any/file.dcm <<'PY'
import re, sys, pydicom

ds = pydicom.dcmread(sys.argv[1], stop_before_pixels=True)
clean = lambda v: re.sub(r"[^A-Za-z0-9-]", "", str(v))
print(clean(ds.ManufacturerModelName) + clean(ds.DeviceSerialNumber))
PY
```

For a Prisma with serial number 166193 this prints `Prisma166193`: answer `Prisma166193@<site>`.

Answers are kept in `dmp.answers.yml`; rerun the same command to resume. Then edit `dmp.json`
(replace any `TODO` / `example.org` value) and check it:

```sh
faire validate dmp.json
```

## 2. Initialize the site's datasets

`faire init` creates one GitLab project per dataset of the plan (streams, raw BIDS,
derivatives, study dataset) under the site group, with protected branches and CI:

```sh
export FAIRE_GITLAB_TOKEN=<token>
faire init dmp.json --platform gitlab --platform-url https://dbp.fedr8.org \
    --group digital-brain-project/<site> --workdir ./<site>-faire --dry-run
```

or alternatively with apptainer:

```sh
apptainer run -B /path/to/storage docker://ghcr.io/neurofedr8/faire:latest init dmp.json --platform gitlab --platform-url https://dbp.fedr8.org \
    --group digital-brain-project/<site> --workdir ./<site>-faire --dry-run
```

!!! warning
    With local stores (`ria+file://`), run this step on the [data host](#data-host): the same
    machine must receive and index the data, and run the runners that process it.

Remove `--dry-run` once the report looks right. After editing `dmp.json`, run `faire init`
again to reconcile the projects with the plan.

Set the CI/CD variables (*Settings > CI/CD > Variables*). The first three are set once on the
`digital-brain-project` group, so every site inherits them:

| Variable | Value |
|---|---|
| `FAIRE_IMAGE` | `ghcr.io/neurofedr8/faire-bids:latest` |
| `FS_LICENSE` | type **File**, the [FreeSurfer license](https://surfer.nmr.mgh.harvard.edu/registration.html) |
| `HF_TOKEN` | masked; a narrower token than the one used for init: write access to the release repositories (git and git-lfs push), without the right to create repositories |
| `FAIRE_GITLAB_TOKEN` | masked; on the **site group** only: the site's access token |

## 3. Deploy the site runners

The runners do all the work on data, so they run on-site, next to the storage.
`faire runners` renders a Docker Compose deployment for one host and registers its runners in
the site group:

```sh
export FAIRE_GITLAB_TOKEN=<group access token>
faire runners https://github.com/neurofedr8/faire-bids.git /srv/faire-runners \
    --platform gitlab --platform-url https://dbp.fedr8.org --group digital-brain-project/<site>
```

or alternatively with apptainer:

```sh
apptainer run -B /path/to/storage docker://ghcr.io/neurofedr8/faire:latest runners https://github.com/neurofedr8/faire-bids.git /srv/faire-runners \
    --platform gitlab --platform-url https://dbp.fedr8.org --group digital-brain-project/<site>
``` 

It asks which roles the host serves, and the paths of the stores:

| Runner tag | Runs | Reaches |
|---|---|---|
| `git-only-runner` | faire's git jobs, validators, protocol checks | git only |
| `faire-runner` | sync, release, verify | both stores |
| `sensitive-runner` | conversion to BIDS, defacing | both stores |
| `preproc-runner` | derivatives (fMRIPrep, sMRIPrep, MRIQC, ...) | open store only |
| `cache-runner` | local container cache | cache store, read-write |

A single host may serve every role.

!!! warning
    `/srv/faire-runners` holds the runner tokens: keep it out of git, readable by its owner only.
    Whoever reaches the Docker socket controls the host; give `sensitive-runner` a host of its
    own when possible.

See the faire-bids [platform setup](https://neurofedr8.github.io/faire-bids/setup/)
for details on storage and runners.


### Starting the site runners:

Now that we have created the runners config, we can start these either:


- with docker-compose:

```sh
cd /srv/faire-runners && docker compose up -d
```

- or with apptainer:

```
TODO: create a container that ships gitlab-runner with the apptainer-slurm runtime. 
```
