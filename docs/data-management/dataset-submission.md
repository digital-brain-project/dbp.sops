# Preparing and submitting your site’s data { #dataset-submission }

This guide is for your site's **Data Champion**. It walks you through checking each recording session, formatting and processing the data, and uploading approved, anonymized files to the Digital Brain Project. It explains what to check at each step, which files can leave your site, and how to verify the upload.

**In order:** save and check each session → put it in the standard DBP format → start fMRI processing as soon as the first usable session is ready → check the exact files you plan to send → upload and verify. Do quality control (QC) as you go, not just at the end.

!!! warning "A private bucket is still an external transfer"
    Treat every upload, including a pilot during the [embargo](#embargo), as a transfer outside your institution. **Only fully anonymized files may be uploaded.** The embargo limits who can see the data; it does not relax requirements for external transfers.

## 1. Save and check each session

- Keep the raw data and instrument exports in your site's restricted storage. Keep the list linking DBP study IDs to participants separate. Neither goes to Hugging Face.
- At scan time, enter the DBP participant study ID, session, task, and run directly on the scanner console wherever it supports those fields. Follow the [DBP naming conventions](naming.md) and use the study ID, not the participant's name, in DBP labels. Recording these labels at the source makes BIDS conversion much easier and reduces the chance of matching a scan to the wrong task log.
- After each session, check that the expected scans or recordings, task logs, and timing signals are present and can open. Check that they belong to the right participant study ID, session, task, and run. Record anything missing, repeated, or unusable; don't reuse a failed session's ID.
- Confirm that your site's processing system has picked up the session and started its checks. If it hasn't, ask your technical contact for help. This happens on-site; it doesn't upload anything to the DBP bucket.

## 2. Review the standard-format files

**BIDS** is the standard way DBP names and organizes recordings, task events, and the files that describe them. A scan can be in BIDS format and still not be ready to share.

| What happens automatically at a configured site | What needs a person |
|---|---|
| After a session is registered, the site system converts it to BIDS and defaces the anatomical scans. It checks the file format, checks that all expected kinds of recordings are present, and compares the session with the scanner protocol once that check has been set up. For MRI, it also generates an image-quality report called **MRIQC**. | Open the session’s review page with your QC reviewer. Confirm the checks passed or warnings were explained. Inspect the reports for motion, artifacts, missing brain coverage, or a face still visible. Confirm that the right tasks and events are paired with the right recordings and that their timing matches. |
| After a reviewer approves and finalizes the session (the **Merge** step on the review page), the site system starts the configured processing jobs, including **fMRIPrep** for fMRI. | Don’t treat a green check or a finished job as sign-off. Have the reviewer approve only after resolving problems or documenting what must be excluded. If the checks or processing job don’t appear, ask your technical contact to investigate. |

See the [session review instructions](data-curation.md) and [QC checklist](qa-qc.md). Your technical contact can use the [event format guide](data-format.md) to check that button presses, stimuli, and other task events are timed against the recording and use the expected labels.

## 3. Start fMRIPrep early and review the results

**For fMRI, start fMRIPrep as soon as the first usable session has passed review and its reference anatomy scan is ready.** fMRIPrep prepares the scans for analysis. You don’t need to wait for the rest of the participants, the upload, or NeuralReport.

- **Review the results as they come in.** Ask the QC reviewer to check that each expected run is present, the brain mask didn’t cut away brain tissue, the scans line up correctly, and the scan and event timing still match. Record runs that need to be reprocessed or left out. Non-fMRI sessions follow their own [processing instructions](preprocessing.md); they don’t wait for fMRIPrep.
- **Run a small [NeuralReport](neuralreport.md) early.** Ask your site or the DBP validation team to run it once a representative session is ready. It checks whether the recordings and events can be read and analyzed together. For games, start with button presses and rendered video where available, plus game events where logged. Use the full report for submission review. If DBP needs the uploaded files to run it, label the package **pending central validation**. NeuralReport does not replace site QC or transfer approval.

## 4. Check the exact files you’ll upload { #external-transfer-checklist }

The Data Champion and QC reviewer should check the **separate upload folder**, not just the on-site dataset. If you can’t confirm a file meets these rules, **leave it out** and note what was withheld.

| Check | What to allow in the upload |
|---|---|
| **Brain-only MRI** | Share only approved, **skull-stripped MRI**: no face, skull, or other non-brain head tissue. **Defacing is not enough.** The defaced full-head scans used for on-site processing stay on-site, along with original DICOMs and raw MRI inputs. Check the shared images, surfaces, and pictures in reports as well. |
| **No participant dates or identities** | Use DBP study IDs only. Remove participant dates and absolute recording times; **do not date-shift them**. Check file names, hidden file information, logs, reports, and media. Keep timing needed for analysis, such as seconds from the start of the recording and the interval between MRI volumes (TR). Don’t include names, identifying notes, or the participant link list. |
| **No participant recordings** | No participant voice, video, or eye-camera recordings. A gameplay or task video must be **silent** unless you verify that its entire audio track contains **only the sound played to the participant** during the task or game. Never use room or microphone audio, even if mixed with the game sound. If unsure, remove all audio tracks and check that the exported video has none. Check separately stored audio and media embedded in other files too. |
| **Only files needed for review and reuse** | Include approved processed data, matching task events and their descriptions, and cleaned QC reports. Unprocessed **non-MRI** recordings, such as MEG, EEG, or iEEG, may be included in BIDS format if fully anonymized and cleared. Leave out original instrument exports, working folders, caches, and unreviewed logs. |

## 5. Put the files in the right folders { #folder-layout }

Ask your technical contact to make a **new upload folder**. Never copy the whole scanner export, local data store, or processing folder to the bucket. Use your site’s assigned bucket, not a new one.

```text
<your site’s assigned bucket>/
  pilots/<batch-id>/          # early sample, if needed
  submissions/v001/           # first group of reviewed sessions; use v002 for a correction
    README.md                 # what’s included, what’s missing, and how to use it
    manifest.tsv              # file list used to verify the upload
    derivatives/fmriprep/     # processed fMRI: brain-only images and matching files
    rawbids/                  # optional: cleared unprocessed non-MRI BIDS only
    support/events/           # matching MRI task events when raw MRI stays on-site
    qc/                       # cleaned quality checks, exceptions, and report status
```

A pilot can use the same layout with fewer files. Use only folders that apply. For an MRI-only submission, generally there’s **no `rawbids/` folder** in the bucket: send processed MRI with the events needed to use it. Leave the standard BIDS filenames and folders intact inside each dataset. In the README, say which sessions are included, what stayed on-site, and whether NeuralReport or other reviews are pending. Don’t include participant dates in the notes.

## 6. Upload, verify, and tell DBP

1. **When to upload:** Start with one representative, approved pilot if DBP needs an early check. For fMRI, prefer a pilot with reviewed, skull-stripped fMRIPrep outputs and matching events. If DBP needs an earlier look, send only cleared events or QC summaries and label the processed data as pending. Never send raw MRI to unblock a pilot. Upload the full submission when the sessions, outputs, and exact upload folder have been reviewed.
2. **Where to upload:** The Data Champion confirms the site’s private bucket in the [DBP Hugging Face bucket directory](https://huggingface.co/buckets/digital-brain-project) and checks that only authorized recipients have access. Upload only the signed-off folder. Ask your technical contact to help with a large transfer.
3. **What to verify:** Have your technical contact compare the uploaded files with the file list and download and open a representative run, its events, and its processed files. Then tell the DBP intake team the exact bucket folder, version, and what’s still pending. Don’t announce an incomplete upload as ready. For corrections, use a new version and note which one it replaces.

## Embargo period and public release { #embargo }

During the embargo, only authorized DBP recipients may review the data in the private bucket. Don’t change the bucket’s visibility, share the data beyond those recipients, or publish it independently. The embargo ends on the public release date DBP sets **after the initial paper**. June is tentative. An upload for private review is not approval to publish.

## Notes for the technical contact

- **What triggers QC:** DataLad tracks files and processing history; `faire` and GitLab CI start jobs on the site’s own runners. See [setup](data-management-setup.md) and [indexing](data-indexing.md). The raw BIDS session runs the metadata and full-payload BIDS validators, stream completeness, and `forbids` when the pilot configuration is in place. MRIQC is a preview for human review. The manual merge into `rawbids` `dev` triggers the configured derivatives; their session outputs have their own review.
- **Checks to keep:** Follow [DBP naming](naming.md) and the [event format guide](data-format.md). Check field-map links, run identity, event clock offsets and drift, dummy volumes, and, for games, episode times, button labels, and stimulus alignment. Use the pinned [fMRIPrep settings](preprocessing.md), confirm the anatomical reference and output spaces, then check volume counts, TR, confound rows, masks, registration, and surfaces. Record the input version, tools, settings, and output spaces. Check the exact exported headers, file timestamps, sidecars, reports, and embedded media again; a BIDS validation pass is not an anonymization check.
- **Packaging and transfer:** Keep brain-masked images in the derivative dataset; never relabel them as raw scans. Preserve derivative metadata and check that task and stimulus references resolve in the upload copy. Export real files, not DataLad pointers or links back to local storage. Validate each BIDS dataset folder separately. For bulk transfer, use [`hf buckets sync --dry-run`](https://huggingface.co/docs/hub/en/storage-buckets#syncing-directories) on the clean export, review the planned paths, then sync without `--delete`. Put relative paths, byte sizes, and SHA-256 checksums in `manifest.tsv`; check paths and sizes for the full upload, and verify downloaded checksums for the pilot and at least a representative sample of a larger submission.
