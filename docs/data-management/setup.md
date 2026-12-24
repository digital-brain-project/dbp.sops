# Data management setup { #data-management-setup }

## Prerequisites

### Compute

Data management runs at the site, using deployed gitlab CI runners. It needs:

- Linux with [git](https://git-scm.com/), [git-annex](https://git-annex.branchable.com/install/)
  and faire, installed with `uv tool install git+https://github.com/neurofedr8/faire` 
  for the setup (if not running through a container)
- a container runtime:
    - [Docker](https://docs.docker.com/engine/install/) with Compose (Podman has not been tested)
    - Apptainer (can also submit large jobs to a Slurm scheduler)
- at least ~20 GB of storage for the container cache and ~40 GB for the computations, depending
  on the acquisition types
- network access to [dbp.fedr8.org](https://dbp.fedr8.org), GitHub and ghcr.io, to huggingface.co
  (for the release), and to the instruments or their receivers (see [indexing](data-indexing.md))

### Storage

- The storage must be persistent, redundant (e.g. RAID, ZFS or erasure coding) and ideally backed
  up
- Space/quota large enough to store all the data of the study.
- Two stores are needed: a **sensitive** one (the streams and undefaced images) and an **open**
  one (de-identified data), see [step 1](#1-bootstrap-the-sites-dmp)
- Any storage type supported by git-annex works; two schemes have been tested:
    - POSIX file storage, directly accessible (`ria+file:///<path>`) or over SSH
      (`ria+ssh://<host>/<path>`, which needs non-interactive, key-based access)
    - S3 object store, with two separate buckets (sensitive and open), each with its own
      credentials and a policy that allows at least read and write (`s3:GetObject`,
      `s3:PutObject`)
- With local stores (`ria+file://`), `faire init`, `faire index` and the runners must all run on
  the same host

### Accounts and tokens

On [dbp.fedr8.org](https://dbp.fedr8.org):

- the site's root group, `digital-brain-project/site-<acronym>`, with the site [acronym](naming.md#site) (created by an admin);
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
apptainer run docker://ghcr.io/neurofedr8/faire:latest https://github.com/neurofedr8/faire-bids.git bootstrap dmp.json
```

| Question | DBP answer |
|---|---|
| title, contact | site's DBP data management plan, its data steward |
| streams | those the site collects: MRI DICOMs, MEG/EEG/iEEG, eye tracking, physio, behavior |
| instruments | `<instrument id>@<acronym>`; for MRI, `ManufacturerModelName` + `DeviceSerialNumber` (e.g. `Prisma166193@bc`) |
| session sets | streams acquired together, e.g. `dicoms+beh`, `ephys+beh`, `beh` |
| local storage | the *open* store: all content except the sensitive one, read by all runners, e.g. `ria+file:///data/dbp-store` or `ria+ssh://hostname.local/data/dbp-store` |
| sensitive storage | a second, separate RIA store for the streams (raw recordings) and undefaced images, only reached by the sensitive and faire runners, e.g. `ria+file:///data/dbp-store-sensitive` or `ria+ssh://hostname.local/data/dbp-store-sensitive` |
| public release URL | `https://huggingface.co/datasets/digital-brain-project/<acronym>.{dataset_id}`, with `<acronym>` the site acronym; type `{dataset_id}` literally, faire replaces it by each dataset's name (`bids`, `fmriprep`, ...) |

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

For a Prisma with serial number 166193 this prints `Prisma166193`: answer `Prisma166193@<acronym>` (the site acronym is lowercase, see [naming](naming.md#site)).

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
    --group digital-brain-project/site-<acronym> --workdir ./<acronym>-faire --dry-run
```

or alternatively with apptainer:

```sh
apptainer run -B /path/to/storage docker://ghcr.io/neurofedr8/faire:latest init dmp.json --platform gitlab --platform-url https://dbp.fedr8.org \
    --group digital-brain-project/site-<acronym> --workdir ./<acronym>-faire --dry-run
```

!!! warning
    With local stores (`ria+file://`), run this step on the [data host](#compute): the same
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

`faire runners` (step 3) also creates the group variable `COMMAND_OPTIONS_SBATCH`, the default
`sbatch` options of the jobs, when you run the runners through Slurm and the group has none. It
never overwrites an existing value; add your `--partition` or `--account` there.

## 3. Deploy the site runners

The runners do all the work on data, so they run on the data host, next to the storage.
`faire runners` renders their deployment for one host and registers them in the site group. It
asks which roles the host serves, the name of the host and the paths of the stores, and renders
two ways of running them (see [below](#starting-the-site-runners)); use one.

Choose where to keep the runners' configuration:

```sh
export GITLAB_RUNNER_CONFIG_PATH=/srv/faire-runners
```

!!! warning
    `$GITLAB_RUNNER_CONFIG_PATH` holds the runner tokens: keep it out of git, readable by its
    owner only. Whoever reaches the Docker socket controls the host; give `sensitive-runner` a
    host of its own when possible.

```sh
export FAIRE_GITLAB_TOKEN=<group access token>
faire runners https://github.com/neurofedr8/faire-bids.git ${GITLAB_RUNNER_CONFIG_PATH} \
    --platform gitlab --platform-url https://dbp.fedr8.org --group digital-brain-project/site-<acronym>
```

or alternatively with apptainer:

```sh
apptainer run -B ${GITLAB_RUNNER_CONFIG_PATH} docker://ghcr.io/neurofedr8/faire:latest runners \
    https://github.com/neurofedr8/faire-bids.git ${GITLAB_RUNNER_CONFIG_PATH} \
    --platform gitlab --platform-url https://dbp.fedr8.org --group digital-brain-project/site-<acronym>
```

| Runner tag | Runs | Reaches |
|---|---|---|
| `git-only-runner` | faire's git jobs, validators, protocol checks | git only |
| `faire-runner` | sync, release, verify | both stores |
| `sensitive-runner` | conversion to BIDS, defacing (with its preparatory steps) | both stores |
| `preproc-runner` | derivatives (fMRIPrep, sMRIPrep, MRIQC, ...) | open store only |
| `cache-runner` | local container cache | cache store, read-write |

A single host may serve every role. See the faire-bids
[platform setup](https://neurofedr8.github.io/faire-bids/setup/) for details on storage and runners.

### Starting the site runners

**With Docker**: the jobs run in privileged containers.

```sh
cd ${GITLAB_RUNNER_CONFIG_PATH} && docker compose up -d
```

**With Apptainer** (e.g. an HPC login node): a custom executor runs each job in an Apptainer
container, through Slurm if you answered `apptainer_slurm` (only the heavy jobs, those of
`sensitive-runner` and `preproc-runner`; the other runners stay on the host). It needs:

- Apptainer (`install-apptainer.sh`, in the runners directory, installs it without root);
- the scripts of `gitlab-ci-custom-executor-slurm-enroot_apptainer` in `/opt/apptainer-runner/src`;
- a work directory for its cache and workspace (the `apptainer_workdir` answer).

Then start the runners, which run from the `faire:latest-runner` image with the host's Slurm
client bound in:

```sh
cd ${GITLAB_RUNNER_CONFIG_PATH}
bash start_runner_slurm_apptainer.sh
```

The script finds `sbatch` in the `PATH` (or `SLURM_BIN_DIR`) and exits without it: on a host
without Slurm, start the runners yourself with
`gitlab-runner run --config config.apptainer.toml`.
