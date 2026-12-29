# Preparing and submitting your site's data { #dataset-submission }

This guide is for your site's **Data Champion**. It walks you through checking each recording session, formatting and processing the data, and uploading approved, anonymized files to the Digital Brain Project. It explains what to check at each step, which files can leave your site, and how to verify the upload.

**Process**

1. Save each session and run quality checks as you go, not just at the end.
2. Confirm that `faire` triggered BIDS conversion and the automated checks. Review anything flagged with your QC reviewer, using DBP's [event formatting](data-format.md) and [naming conventions](naming.md) as guides.
3. For fMRI, confirm that fMRIPrep starts automatically after the first usable session is approved and merged and its reference anatomy scan is ready. Review the results as they come in.
4. Check that the upload folder contains all expected files and that each file is deidentified and cleared to share.
5. Upload to your site's Hugging Face bucket and verify the transfer.

!!! warning "A private bucket is still an external transfer"
    Treat every upload to Hugging Face, including a pilot during the [embargo](#embargo), as a transfer outside your institution. **Only fully anonymized files may be uploaded.** The embargo limits who can see the data; it does not change requirements for external transfers.

## 1. Save and check each session

- Keep your original recordings and instrument exports in your site's restricted storage. Keep the list linking DBP study IDs to participants separate. Neither goes into Hugging Face.
- At scan time, enter the DBP participant study ID, session, task, and run directly on the scanner console wherever it supports those fields. Follow the [DBP naming conventions](naming.md) and use the study ID, not the participant's name, in DBP labels. Recording these labels at the source makes BIDS conversion much easier and reduces the chance of matching a scan to the wrong task log.
- After each session, check that the expected scans or recordings, task logs, and timing signals are present and can open. Check that they belong to the right participant study ID, session, task, and run. Record anything missing, repeated, or unusable; don't reuse a failed session's ID.
- **Confirm the session appears on your site's DBP GitLab review page.** If it doesn't appear or the checks haven't started, ask your technical contact to confirm that all expected files arrived and that `faire` indexed them.

!!! info "What is faire?"
    `faire` is the tool DBP uses to match incoming files to the right study ID and session. This step is called [indexing](data-indexing.md). It opens or updates a review page in [DBP GitLab](https://dbp.fedr8.org) and starts conversion and quality checks on your site's computers. At some sites this happens automatically when the equipment finishes sending the files; otherwise, your technical contact starts it manually.

    GitLab is where you see the checks and review the session. The recordings stay on-site. Uploading approved files to Hugging Face is a separate step. For setup details, see the [Data Management Setup SOP](setup.md).

### Start with one session per stream

A stream is one kind of data your site collects, such as fMRI, MEG, task logs and toolbox outputs, physiological measurements, or OBS screen recordings. Ask your technical contact to index one representative session for each configured stream, where collected. Use the same session for streams recorded together, and check that the files can be matched by study ID, session, task, and run.

- **Index first, then check the conversion.** The on-site indexing step does not wait for BIDS validation. The GitLab checks run afterward. Keep the collected originals on-site; ask your technical contact to track corrections to filenames, folder structure, or conversion in Git so they can be reviewed and repeated.
- **Scale up the streams that work.** Once a pilot stream converts correctly and passes review, process the rest of its sessions. If a stream fails, fix and rerun it on the pilot session before processing the rest. Start indexing task logs in parallel; their converters do not have to be finished first.

## 2. Review the standard-format files

**BIDS** is the standard way DBP names and organizes recordings, task events, and the files that describe them.

| What happens automatically at a configured site | What needs a person |
|---|---|
| Once `faire` indexes the session, GitLab starts automated jobs on your site's computers. These jobs convert the recordings to BIDS, deface anatomical scans, check the file format, and look for missing recordings. For MRI, the jobs generate an image-quality report called **MRIQC** and, if configured, check that the scans match the expected scanner settings. | Open the session's review page with your QC reviewer. Confirm the checks passed or warnings were explained. Inspect the reports for motion, artifacts, missing brain coverage, or a face still visible. Confirm that the right tasks and events are paired with the right recordings and that their timing matches. |
| After a reviewer approves and finalizes the session (the **Merge** step on the review page), the site system starts the configured processing jobs, including **fMRIPrep** for fMRI. | Don't treat a green check or a finished job as sign-off. Have the reviewer approve only after resolving problems or documenting what must be excluded. If the checks or processing job don't appear, ask your technical contact to investigate. |

See the [session review instructions](data-curation.md) and [QC checklist](qa-qc.md). Your technical contact can use the [event format guide](data-format.md) to turn toolbox outputs into task events and check that the labels and timing match the recording. For MEG, don't use fMRI volume numbers from Multi-task Battery (MTB) logs as event times. Use verified triggers in the MEG recording (for example, in the `.fif` file), where available, to align the task events. If the timing can't be verified, flag it for review.

## 3. Confirm fMRIPrep starts early and review the results

**For fMRI, review the first usable session as soon as its reference anatomy scan is ready.** Once the initial checks pass and the reviewer approves and merges the session, the `faire` workflow starts fMRIPrep automatically. Check in GitLab that the job has started; if it hasn't, ask your technical contact. You don't need to wait for the rest of the participants, the upload, or NeuralReport.

- **Review the results as they come in.** Ask the QC reviewer to check that each expected run is present, the brain mask didn't cut away brain tissue, the scans line up correctly, and the scan and event timing still match. Record runs that need to be reprocessed or left out. Non-fMRI sessions follow their own [processing instructions](preprocessing.md); they don't wait for fMRIPrep.
- **Run a small [NeuralReport](neuralreport.md) early.** Ask your site or the DBP validation team to run it once a representative session is ready. It checks whether the recordings and events can be read and analyzed together. For games, start with button presses and rendered video where available, plus game events where logged. Use the full report for submission review. If DBP needs the uploaded files to run it, label the package **pending central validation**. NeuralReport does not replace site QC or transfer approval.

## 4. Check the exact files you'll upload { #external-transfer-checklist }

The Data Champion and QC reviewer should check the **separate upload folder**, not just the on-site dataset. If you can't confirm a file meets these rules, **leave it out** and note what was withheld.

| Check | What to allow in the upload |
|---|---|
| **Defaced MRI** | Before sharing MRI, confirm that facial features have been removed from anatomical scans and any other images that show them. Check that defacing removed the face without cutting into the brain. Check surfaces and pictures in reports for visible facial features too. Defacing does not replace approval for external transfer. Keep original DICOMs and undefaced images on-site. |
| **No participant dates or identities** | Use DBP study IDs only. Remove participant dates and absolute recording times; **do not date-shift them**. Check file names, hidden file information, logs, reports, and media. Keep timing needed for analysis, such as seconds from the start of the recording and the interval between MRI volumes (TR). Don't include names, identifying notes, or the participant link list. |
| **No identifying participant media** | Keep participant voice recordings and images or video of the participant, including eye-camera footage, on-site. A gameplay or task video must be **silent** unless you verify that its entire audio track contains **only the sound played to the participant** during the task or game. Never use room or microphone audio, even if mixed with the game sound. If unsure, remove all audio tracks and check that the exported video has none. Check separately stored audio and media embedded in other files too. |
| **Eye-tracking measurements** | You may include cleared measurements such as gaze coordinates, pupil size, and blink times, with timing relative to the recording and no identifying metadata. Check that the export contains no eye images or video, including footage embedded in the eye-tracker file. |
| **Only files needed for review and reuse** | Include approved processed data, matching task events and their descriptions, and cleaned QC reports. Include unprocessed BIDS recordings only if your site has cleared them for this transfer and they meet the checks above. Unprocessed BIDS means the recordings have not been preprocessed; it does not mean the original instrument exports, which stay on-site. Leave out working folders, caches, and unreviewed logs. |

## 5. Put the files in the right folders { #folder-layout }

Ask your technical contact to make a **new upload folder**. Never copy the whole scanner export, local data store, or processing folder to the bucket. Use your site's assigned bucket, not a new one.

```text
<your site's assigned bucket>/
  pilots/<batch-id>/          # early sample, if needed
  submissions/v001/           # first group of reviewed sessions; use v002 for a correction
    README.md                 # what's included, what's missing, and how to use it
    manifest.tsv              # file list used to verify the upload
    derivatives/fmriprep/     # approved processed fMRI and matching files
    rawbids/                  # optional: unprocessed BIDS cleared for transfer
      participants.tsv        # recommended: one row per included participant, using DBP study IDs
      phenotype/              # optional: cleared questionnaire measures
      sub-.../ses-.../func/    # fMRI and any matching BIDS eye-tracking files
      stimuli/                # optional: approved files referenced by BIDS task events
    extras/                   # optional companion files outside the BIDS dataset
      events/                 # event files when the raw recording stays on-site
      eyetracking/            # cleared eye-tracking measurements shared outside raw BIDS
      physio/                 # cleared pulse, breathing, or similar measurements shared separately
      stimuli/                # approved gameplay frames.h5 or other stimulus-only video
    qc/                       # cleaned quality checks, exceptions, and report status
```

A pilot can use the same layout with fewer files. Use only folders that apply.

- **Participant list:** BIDS recommends a [`participants.tsv` file](https://bids-specification.readthedocs.io/en/stable/modality-agnostic-files/data-summary-files.html#participants-file) at the top level of `rawbids/`. Include one row per participant in that dataset, using the matching `sub-...` study ID in the `participant_id` column. An ID-only file is fine. If cleared for transfer, `handedness` can go in `participants.tsv` (for example, `participant_id` = `sub-db01`, `handedness` = `left`). Describe any extra columns in `participants.json`. If you're sharing only processed data, a separate participant list is optional.
- **Screening and questionnaire data:** The [Recruitment and Screening SOP](../recruitment.md#demographic-information) describes what sites collect, including dominant hand and [video game familiarity](../recruitment.md#video-game-familiarity-assessment). That is a collection checklist, not a list of fields to upload. If questionnaire measures are cleared for transfer with raw BIDS, put them in a separate [BIDS `phenotype/` table](https://bids-specification.readthedocs.io/en/stable/modality-agnostic-files/phenotypic-and-assessment-data.html) keyed by the same `participant_id`. For example, `rawbids/phenotype/game_familiarity.tsv` could contain cleared gameplay experience measures, with a matching JSON file that explains the questions and units. This filename is illustrative. Keep original screening forms, survey tokens, and the list that links study IDs to people's identities on-site.
- **If you include raw BIDS:** Keep task event tables (`_events.tsv`) and the JSON files that describe them in their normal BIDS locations, usually beside the matching recording (for fMRI, in `func/`). Put approved files that were shown or played during the task in `rawbids/stimuli/`. If the event table uses the `stim_file` column, its paths start inside `stimuli/`. See the [BIDS events specification](https://bids-specification.readthedocs.io/en/stable/modality-agnostic-files/events.html).
- **If the matching raw recording stays on-site:** Send the approved processed data and any cleared event tables and JSON descriptions needed to use it. For the upload layout shown here, put the event files in `extras/events/` and any approved stimulus files they need in `extras/stimuli/`. The `extras/` folder is outside the BIDS dataset; it is not part of the BIDS standard. Keep the original BIDS event filenames and explain in the README which processed runs the events match and how to find the stimulus files. Check that the files and references work from the upload copy.
- **Eye tracking:** If you're sharing the matching raw BIDS run, ask your technical contact to put the cleared measurements beside it (for fMRI, in `func/`) as a compressed `_physio.tsv.gz` table with a matching `_physio.json` description. See [BIDS eye tracking](https://bids-specification.readthedocs.io/en/stable/modality-specific-files/physiological-recordings.html#eye-tracking). If you're sending the measurements separately, use `extras/eyetracking/` and note the matching run and timing in the README. Do not include eye-camera images or video.
- **Other physiological measurements:** If cleared for transfer with the matching BIDS run, put continuous measurements such as pulse and breathing beside that run in the [BIDS physiological recording format](https://bids-specification.readthedocs.io/en/stable/modality-specific-files/physiological-recordings.html). If the matching raw run stays on-site and the measurements are cleared to share separately, put them in `extras/physio/`. In either case, keep the timing information needed to align the measurements to the run. Do not upload original device exports.
- **Gameplay video (`frames.h5`) and OBS screen recordings:** Keep rendered gameplay in `frames.h5`, separate from the event table, as described in the [DBP event formatting SOP](data-format.md#games-gameplay). Keep the original OBS capture on-site. If the site clears a copy that contains only the screen content shown to the participant, with no identifying overlays, camera footage, or microphone audio, it can go alongside `frames.h5` under `extras/stimuli/`. Put each file in a folder named for the matching subject, session, task, and run. In the README, explain how the video timing lines up with the recording. Keep only audio played to the participant; if unsure, send silent video.

In the README, say which sessions are included, what stayed on-site, and whether NeuralReport or other reviews are pending. Don't include participant dates in the notes.

## 6. Upload, verify, and tell DBP

1. **When to upload:** Prioritize getting fMRI and MEG through conversion, anonymization, and review, along with the task events needed to use them. If DBP needs an early check, send a cleared pilot rather than waiting for every session. For fMRI, prefer reviewed fMRIPrep outputs with matching events. A stream that still needs work, such as OBS video, need not delay a cleared batch. List anything missing or pending in the README and send it in a new version once it is ready. The on-site indexing process is not a shortcut around [checking the exact files you'll upload](#external-transfer-checklist): review and clear every file before transfer, including pilot files.
2. **Where to upload:** The Data Champion confirms the site's private bucket in the [DBP Hugging Face bucket directory](https://huggingface.co/buckets/digital-brain-project) and checks that only authorized recipients have access. Upload only the signed-off folder. Ask your technical contact to help with a large transfer.
3. **What to verify:** Have your technical contact compare the uploaded files with the file list and download and open a representative run, its events, and its processed files. Then tell the DBP intake team the exact bucket folder, version, and what's still pending. Don't announce an incomplete upload as ready. For corrections, use a new version and note which one it replaces.

## Embargo period and public release { #embargo }

During the embargo, only authorized DBP recipients may review the data in the private bucket. Don't change the bucket's visibility, share the data beyond those recipients, or publish it independently. The embargo ends on the public release date DBP sets **after the initial paper**. June is tentative. An upload for private review is not approval to publish.

## Notes for the technical contact

- **What triggers QC:** DataLad tracks files and processing history; `faire` and GitLab CI start jobs on the site's own runners. See [setup](setup.md) and [indexing](data-indexing.md). The raw BIDS session runs the metadata and full-payload BIDS validators, stream completeness, and `forbids` when the pilot configuration is in place. MRIQC is a preview for human review. The manual merge into `rawbids` `dev` triggers the configured derivatives; their session outputs have their own review.
- **Checks to keep:** Follow [DBP naming](naming.md) and the [event format guide](data-format.md). Check field-map links, run identity, event clock offsets and drift, dummy volumes, and, for games, episode times, button labels, and stimulus alignment. Use the pinned [fMRIPrep settings](preprocessing.md), confirm the anatomical reference and output spaces, then check volume counts, TR, confound rows, masks, registration, and surfaces. Record the input version, tools, settings, and output spaces. Check the exact exported headers, file timestamps, sidecars, reports, and embedded media again; a BIDS validation pass is not an anonymization check.
- **Packaging and transfer:** Keep brain-masked images in the derivative dataset; never relabel them as raw scans. Preserve derivative metadata and check that task and stimulus references resolve in the upload copy. Export real files, not DataLad pointers or links back to local storage. Validate each BIDS dataset folder separately. For bulk transfer, use [`hf buckets sync --dry-run`](https://huggingface.co/docs/hub/en/storage-buckets#syncing-directories) on the clean export, review the planned paths, then sync without `--delete`. Put relative paths, byte sizes, and SHA-256 checksums in `manifest.tsv`; check paths and sizes for the full upload, and verify downloaded checksums for the pilot and at least a representative sample of a larger submission.
