# Preparing and submitting your site's data { #dataset-submission }

This guide is for your site's **Data Champion**. It walks you through checking each recording session, formatting and processing the data, and uploading approved, anonymized files to the Digital Brain Project. Use the bold instructions as a checklist, and open the extra details when you need them.

## Process at a glance

1. **Save and check each session as you go.**
2. **Review the BIDS conversion and flag any problems.**
3. **Confirm that fMRIPrep starts early for fMRI.**
4. **Check that every file is safe and cleared to share.**
5. **Put the approved files in a separate upload folder.**
6. **Upload to your site's Hugging Face bucket and verify the transfer.**

!!! warning "A private bucket is still an external transfer"
    **Upload only fully anonymized files that your site has cleared for external transfer.** This applies to every upload, including a pilot during the [embargo](#embargo). The embargo limits who can see the data; it does not change the transfer requirements.

## 1. Save and check each session

- **Keep the original recordings and instrument exports on-site.** Store them in your site's restricted storage, separately from the list linking DBP study IDs to participants. Neither goes to Hugging Face.
- **Enter the study ID, session, task, and run on the scanner console whenever possible.** Follow the [DBP naming conventions](naming.md) and use the study ID, not the participant's name, in DBP labels. Recording these labels at the source makes BIDS conversion easier and reduces the chance of matching a scan to the wrong task log.
- **Check that the files for each session are complete and readable.** Look for scans or recordings, task logs, and timing signals. Verify the study ID, session, task, and run. Record anything missing, repeated, or unusable; don't reuse a failed session's ID.
- **Confirm that the session appears on your site's DBP GitLab review page.** If it doesn't appear or the checks haven't started, ask your technical contact to confirm that the files arrived and that `faire` indexed them.

??? info "What is faire?"
    `faire` matches incoming files to the right study ID and session. This step is called [indexing](data-indexing.md). It opens or updates a review page in [DBP GitLab](https://dbp.fedr8.org) and starts conversion and quality checks on your site's computers. At some sites this happens automatically when the equipment finishes sending the files; otherwise, your technical contact starts it manually.

    GitLab is where you see the checks and review the session. The recordings stay on-site. Uploading approved files to Hugging Face is a separate step. For setup details, see the [Data Management Setup SOP](setup.md).

### Start with one session per stream

- **Index one representative session for each kind of data your site collects.** A stream is a kind of data, such as fMRI, MEG, task logs or toolbox outputs, physiological measurements, or OBS screen recordings. Use the same session for streams recorded together. Check that the files match by study ID, session, task, and run.
- **Check the conversion after indexing.** On-site indexing does not wait for BIDS validation; the GitLab checks run afterward. Index task logs in parallel even if their converters still need work. Ask your technical contact to track any corrections to filenames, folders, or conversion in Git so they can be reviewed and repeated.
- **Process the remaining sessions once a stream passes review.** If a stream fails, fix and rerun the pilot session before processing the rest of that stream.

## 2. Review the standard-format files

BIDS is the standard way DBP names and organizes recordings, task events, and the files that describe them.

- **Review the automated checks in GitLab with your QC reviewer.** Confirm the checks passed or the warnings were explained. Check the MRIQC report for motion, artifacts, and missing brain coverage, and check that defacing removed facial features without damaging the brain. A green check is not a human sign-off.
- **Check that tasks and events match the right recordings.** Ask your technical contact to use the [event formatting guide](data-format.md) to convert toolbox outputs and check event labels and timing.
- **Approve and merge the session only after reviewing flagged issues.** Resolve problems or document what must be excluded. Ask your technical contact to investigate missing checks or jobs. See the [session review instructions](data-curation.md) and [QC checklist](qa-qc.md).

??? info "What GitLab does automatically"
    - **Look for BIDS conversion and QC after indexing.** Once `faire` indexes a session, GitLab starts jobs on your site's computers to convert the recordings to BIDS, deface anatomical scans, check the file format, and look for missing recordings. For MRI, the jobs generate an image-quality report called **MRIQC** and, if configured, check the scanner settings against the protocol.
    - **Look for preprocessing jobs after the reviewer merges the session.** The reviewer uses the **Merge** step on the review page. The site workflow then starts the configured jobs, including fMRIPrep for fMRI.

??? note "How to check Multi-task Battery timing for MEG"
    **Align MEG task events to verified timing signals in the MEG recording.** Use verified triggers in the `.fif` file where available, not fMRI volume numbers from Multi-task Battery (MTB) logs. Flag timing you can't verify.

## 3. Confirm fMRIPrep starts early and review the results

- **Confirm that fMRIPrep starts after the first usable fMRI session is approved and merged.** Review that session as soon as its reference anatomy scan is ready. The `faire` workflow starts fMRIPrep automatically; check GitLab and ask your technical contact if the job doesn't start. Don't wait for the remaining participants, the upload, or NeuralReport.
- **Review the fMRIPrep results as they come in.** Ask the QC reviewer to check for missing runs, brain tissue cut away by the mask, poor scan alignment, or timing mismatches. Record anything that needs reprocessing or exclusion. Non-fMRI sessions follow their own [processing instructions](preprocessing.md); they don't wait for fMRIPrep.
- **Ask for a small NeuralReport once a representative session is ready.** Your site or the DBP validation team can run it. The report checks whether recordings and events can be read and analyzed together; it doesn't replace site QC or transfer approval.

??? note "When to run more NeuralReport checks"
    **Use the full report for submission review when it is available.** For games, start with button presses and rendered video where available, plus game events where logged. If DBP needs the uploaded files to run the report, label the package **pending central validation**. See the [NeuralReport SOP](neuralreport.md).

## 4. Check the exact files you'll upload { #external-transfer-checklist }

**Review the separate upload folder with your QC reviewer.** Don't rely on checks on the on-site dataset alone. If you can't confirm that a file meets these rules, leave it out and note what was withheld.

- **Confirm that MRI images have been defaced.** Check that facial features are removed from anatomical scans and any other images that show them, without cutting into the brain. Check surfaces and report images too. Defacing does not replace external-transfer approval. Keep original DICOMs and undefaced images on-site.
- **Remove participant identifiers, dates, and absolute recording times.** Use DBP study IDs only and don't date-shift participant dates for this transfer. Check filenames, hidden file information, logs, reports, and media. Keep scientific timing, such as seconds from the start of the recording and the interval between MRI volumes (TR). Leave out names, identifying notes, and the participant link list.
- **Keep participant voice recordings and images off the upload.** This includes eye-camera images and video. Check separately stored audio and media embedded in other files as well.
- **Keep task and gameplay videos silent unless the audio is stimulus-only.** Keep audio only if you can verify that the entire track contains only sound played to the participant during the task or game. Never include room or microphone audio, even if mixed with game sound. If unsure, remove all audio tracks and verify the export has none.
- **Share only cleared eye-tracking measurements, not eye-camera footage.** Gaze coordinates, pupil size, and blink times can be included if cleared, with timing relative to the recording and no identifying metadata. Check the export for embedded eye images or video.
- **Include only the files needed for review and reuse.** Include approved processed data, matching task events and their descriptions, and cleaned QC reports. Include unprocessed BIDS recordings only if your site has cleared them for this transfer. These are recordings in BIDS format, not original instrument exports. Leave out working folders, caches, and unreviewed logs.

## 5. Put the files in the right folders { #folder-layout }

- **Ask your technical contact to create a clean upload folder.** Use your site's assigned bucket. Never copy the whole scanner export, local data store, or processing folder. Use only the folders that apply; a pilot can use the same layout with fewer files.
- **Write a README that explains what's in the upload.** List the included sessions by study ID, what stayed on-site, and whether any streams or reviews are pending. Explain how companion files match the recordings. Don't include participant dates.

??? example "Example upload folder layout"
    ```text
    <your site's assigned bucket>/
      pilots/<batch-id>/          # early sample, if needed
      submissions/v001/           # first reviewed batch; use v002 for a correction
        README.md                 # what's included, what's missing, and how to use it
        manifest.tsv              # file list used to verify the upload
        derivatives/fmriprep/     # approved processed fMRI and matching files
        rawbids/                  # optional: unprocessed BIDS cleared for transfer
          participants.tsv        # recommended: one row per included participant
          phenotype/              # optional: cleared questionnaire measures
          sub-.../ses-.../func/    # fMRI and matching BIDS files, including eye tracking
          stimuli/                # approved files referenced by BIDS task events
        extras/                   # optional companion files outside the BIDS dataset
          events/                 # event files when the raw recording stays on-site
          eyetracking/            # cleared eye-tracking measurements shared separately
          physio/                 # cleared pulse, breathing, or similar measurements
          stimuli/                # approved gameplay frames.h5 or other stimulus-only video
        qc/                       # cleaned quality checks, exceptions, and report status
    ```

??? note "Where to put task events and stimulus files"
    - **Keep BIDS task events beside their matching raw recordings.** Keep `_events.tsv` files and their JSON descriptions in their normal BIDS locations, usually beside the recording (in `func/` for fMRI). Put approved stimulus files in `rawbids/stimuli/`. If the event table uses a `stim_file` column, its paths start inside `stimuli/`. See the [BIDS events specification](https://bids-specification.readthedocs.io/en/stable/modality-agnostic-files/events.html).
    - **Use `extras/` for cleared companion files when the raw recording stays on-site.** In this upload layout, put event tables and JSON descriptions in `extras/events/` and any needed stimulus files in `extras/stimuli/`. This folder is outside the BIDS dataset and is not part of the BIDS standard. Keep the original BIDS event filenames. Explain how they match the processed runs and check that the references work from the upload copy.

??? note "Where to put the participant list and questionnaire data"
    - **List participants by study ID in `rawbids/participants.tsv`.** BIDS [recommends this file](https://bids-specification.readthedocs.io/en/stable/modality-agnostic-files/data-summary-files.html#participants-file) with one row per included participant and a `participant_id` column. An ID-only file is fine. If cleared for transfer, add fields such as `handedness` (e.g., `sub-db01`, `left`) and describe any extra columns in `participants.json`. A separate participant list is optional for processed-only uploads.
    - **Keep cleared questionnaire measures in a separate BIDS assessment table.** The [Recruitment and Screening SOP](../recruitment.md#demographic-information) describes what sites collect, including dominant hand and [video game familiarity](../recruitment.md#video-game-familiarity-assessment); it doesn't require uploading those fields. If cleared, put questionnaire measures in a [BIDS `phenotype/` table](https://bids-specification.readthedocs.io/en/stable/modality-agnostic-files/phenotypic-and-assessment-data.html), using the same `participant_id` values. For example, `rawbids/phenotype/game_familiarity.tsv` could have a matching JSON file explaining the questions and units. This filename is illustrative. Keep original forms, survey tokens, and the participant link list on-site.

??? note "Where to put eye tracking, physiology, and gameplay video"
    - **Put cleared eye-tracking measurements beside the matching BIDS run when sharing it.** For fMRI, use `func/` with a `_physio.tsv.gz` table and matching `_physio.json`. See [BIDS eye tracking](https://bids-specification.readthedocs.io/en/stable/modality-specific-files/physiological-recordings.html#eye-tracking). If the run stays on-site, use `extras/eyetracking/` and describe the matching run and timing in the README. Don't include eye-camera images or video.
    - **Put cleared pulse and breathing measurements beside the matching BIDS run when sharing it.** Use the [BIDS physiological recording format](https://bids-specification.readthedocs.io/en/stable/modality-specific-files/physiological-recordings.html). If the raw run stays on-site, use `extras/physio/` for separately cleared measurements. Preserve the timing needed to align them to the run. Don't upload original device exports.
    - **Put approved gameplay or screen recordings in `extras/stimuli/`.** Keep rendered gameplay in `frames.h5`, separate from the event table, as described in the [event formatting SOP](data-format.md#games-gameplay). Keep the original OBS capture on-site. If your site clears a copy showing only the task or game as presented to the participant, with no identifying overlays, camera footage, or microphone audio, include that copy. Name each folder for the matching subject, session, task, and run, and explain the video timing in the README. Keep only audio played to the participant; if unsure, send silent video.

## 6. Upload, verify, and tell DBP

1. **Prioritize cleared fMRI and MEG with their matching task events.** If DBP needs an early check, send a cleared pilot rather than waiting for every session. For fMRI, prefer reviewed fMRIPrep outputs with matching events. Streams that still need work, such as OBS video, need not delay a cleared batch. List anything pending in the README and send it in a new version once ready.
2. **Upload only the reviewed folder to your site's assigned private bucket.** Find it in the [DBP Hugging Face bucket directory](https://huggingface.co/buckets/digital-brain-project) and confirm that only authorized recipients have access. Complete the [external-transfer checklist](#external-transfer-checklist) for every file, including pilot files. On-site indexing does not replace this check. Ask your technical contact to help with a large transfer.
3. **Verify the upload before telling DBP it is ready.** Have your technical contact compare the uploaded files with the file list and download and open a representative run, its events, and its processed files. Send the DBP intake team the exact bucket folder, version, and anything still pending. For corrections, use a new version and note which one it replaces.

## Embargo period and public release { #embargo }

**Keep the upload private until DBP coordinates public release.** During the embargo, only authorized DBP recipients may review data in the private bucket. Don't change the bucket's visibility, share the data beyond those recipients, or publish it independently. The embargo ends on the public release date DBP sets after the initial paper. June is tentative. An upload for private review is not approval to publish.

## Notes for the technical contact

??? note "Technical checks and transfer details"
    - **Check that the automated jobs ran for the session.** DataLad tracks files and processing history; `faire` and GitLab CI start jobs on the site's own runners. See [setup](setup.md) and [indexing](data-indexing.md). Raw BIDS checks cover metadata, full files, stream completeness, and `forbids` when the pilot configuration is in place. MRIQC is a preview for human review. The manual merge into `rawbids` `dev` triggers the configured derivatives, which have their own review.
    - **Verify run identity, timing, and the preprocessing results.** Follow [DBP naming](naming.md) and the [event format guide](data-format.md). Check field-map links, clock offsets and drift, dummy volumes, and, for games, episode times, button labels, and stimulus alignment. Use the pinned [fMRIPrep settings](preprocessing.md). Confirm the anatomical reference and output spaces; check volume counts, TR, confound rows, masks, registration, and surfaces. Record input versions, tools, settings, and output spaces.
    - **Check metadata and references in the actual upload copy.** Review headers, file timestamps, sidecars, reports, and embedded media. A BIDS pass is not an anonymization check. Keep brain-masked images in the derivative dataset, preserve derivative metadata, and validate each BIDS dataset folder separately. Export real files, not DataLad pointers or links to local storage.
    - **Preview the bulk transfer and verify the uploaded files.** Use [`hf buckets sync --dry-run`](https://huggingface.co/docs/hub/en/storage-buckets#syncing-directories) on the clean export, review the planned paths, then sync without `--delete`. Put relative paths, byte sizes, and SHA-256 checksums in `manifest.tsv`. Check paths and sizes for the full upload and verify downloaded checksums for the pilot and a representative sample of a larger submission.
