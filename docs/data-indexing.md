# Data indexing { #data-indexing }

Indexing adds the files received from an instrument to a **stream instance**: one repository
per stream and instrument, created by `faire init`, e.g.
`dbp/<site>/sourcedata/dicoms/<site>_<instrument id>`. `faire index` stores the content in the
site's sensitive store, pushes the history to GitLab, and the push opens (or updates) the
session for curation (see [Data curation](data-curation.md)).

## Identifying sessions

Each received item (a top-level folder or file) is attributed to a subject and session by the
stream's heuristic, which matches `sub-<subject>_ses-<session>[_pilot]`:

| Stream | Matched against | Example |
|---|---|---|
| MRI DICOMs | DICOM `PatientName`, entered at the console | `sub-W01_ses-01` |
| other streams | the item name | `sub-W01_ses-01/`, `sub-W01_ses-01_pilot.edf` |

The instrument is read from the DICOM headers (MRI) or is the stream's only one; items from
another instrument are refused. See [Naming conventions](naming.md).

!!! warning
    A wrong `PatientName` or file name lands the data in the wrong session. Check it before
    the acquisition starts.

## Manual indexing

From any machine of the site that reaches the received files and the sensitive store:

```sh
export FAIRE_GITLAB_TOKEN=<token allowed to push to the stream>
faire index https://dbp.fedr8.org/dbp/<site>/sourcedata/<stream>/<instance>.git \
    /path/to/received --dry-run
```

Each top-level entry of `/path/to/received` is one item; `--item` indexes the directory itself
as the only item. The instance is cloned once into `--clone` (default `./<instance>`) and
reused. Remove `--dry-run` to index.

## Indexing from a data receiver

Indexing can be triggered by the receiver itself once a session is complete. With DCMTK's
`storescp` as the DICOM receiver of the MRI console:

```sh
storescp --output-directory /data/incoming \
    --sort-on-study-uid study \
    --eostudy-timeout 60 \
    --exec-on-eostudy "faire index --item --clone /data/faire/<instance> \
        https://dbp.fedr8.org/dbp/<site>/sourcedata/dicoms/<instance>.git #p" \
    <port>
```

`#p` is the folder of the study just received; `--eostudy-timeout` is how long without new
images ends a study. The same pattern applies to other receivers (a sync of the task computer,
the MEG acquisition machine) when they can run a command after a transfer.

!!! note "TODO"
    Per-site receivers (DICOM node, MEG, eye tracker, task PC), their service units, the token
    they use and the handling/clean-up of `/data/incoming` once indexed.
