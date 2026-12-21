# Data curation { #data-curation }

Curation happens on the DBP GitLab, [https://dbp.fedr8.org](https://dbp.fedr8.org/digital-brain-project/site-<acronym>): each
session is converted and checked on its own branch and reaches the dataset only after a human
review. Nobody merges through the GitLab interface; faire does, once the session is approved.

## Session merge requests

Once a session is indexed, the raw BIDS project of the site (`digital-brain-project/site-<acronym>/rawbids`) opens a
branch `convert/<sample>` (`convert-pilot/<sample>` for pilots) with a draft merge request.
Its pipeline:

1. converts the streams to BIDS (heudiconv, MNE-BIDS, behavioral logs, ...) and defaces the
   anatomical images;
2. runs the checks: `bids-validator`, protocol compliance (`forbids`), `completeness` (every
   stream of the session indexed);
3. links the reports in the merge request, including MRIQC reports for MRI sessions (the
   `derivatives/mriqc` preview).

## Reviewing a session

- [ ] All blocking checks pass; open failures are understood.
- [ ] MRIQC reports and defacing look right.
- [ ] Participant and session information match the acquisition notes.
- [ ] Approve the merge request (someone other than faire's token user).
- [ ] Run the manual `merge` job of the session pipeline.

The merge into `dev` triggers the derivatives (fMRIPrep, sMRIPrep, ...), each of which opens its
own session merge request, reviewed the same way.

| Situation | Action |
|---|---|
| a stream was not acquired | run the manual `mark-missing-<stream>` job, then review |
| data was indexed under a wrong name | fix and re-index; close the merge request |
| first session on a new scanner, no pilot | run the manual `use-as-pilot` job; review the protocol configuration it proposes to `base` |

## Protocol configuration from pilots

Each pilot session merged into `pilot` runs `forbids init`, which faire proposes as a draft
merge request into `base` (`.forbids/`). Adjust tolerances and optional series there before
merging; later proposals keep these edits. Protocol compliance is not checked until that
configuration is merged.

!!! note "TODO"
    Who reviews at each site, response time, escalation of protocol deviations, link to
    [Quality Assessment and Control](qa-qc.md).
