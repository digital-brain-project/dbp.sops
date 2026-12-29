# Preparing and submitting your site's data { #dataset-submission }

This guide walks your site's **Data Champion** through checking, formatting, and uploading data for the Digital Brain Project. Use the instructions as a checklist and open the details as needed.

## Process at a glance

1. Save and check each session as you go.
2. Review the BIDS conversion and flag any problems.
3. Confirm that fMRIPrep starts early for fMRI.
4. Check every file for identifying information.
5. Put the files in a separate upload folder.
6. Upload to your site's Hugging Face bucket and verify the transfer.

!!! warning "A private bucket is still an external transfer"
    **Upload only fully anonymized files, even for a pilot during the [embargo](#embargo).**

## 1. Save and check each session

- **Keep original recordings and instrument exports on-site.** Store them, including original DICOMs and raw scans, separately from the list linking study IDs to participants.
- **Enter the study ID, session, task, and run on the scanner console whenever possible.** Follow the [DBP naming conventions](naming.md) and use the study ID, not the participant's name, in DBP labels. Recording these labels at the source makes BIDS conversion easier and reduces the chance of matching a scan to the wrong task log.
- **Check that the files for each session are complete and readable.** Look for scans or recordings, task logs, and timing signals. Verify the study ID, session, task, and run. Record anything missing, repeated, or unusable; don't reuse a failed session's ID.
- **Confirm that the session appears on your site's DBP GitLab review page.** If it doesn't appear or the checks haven't started, ask your technical contact to confirm that the files arrived and that `faire` indexed them.

??? info "What is faire?"
    `faire` matches incoming files to the right study ID and session. This step is called [indexing](data-indexing.md). It opens or updates a review page in [DBP GitLab](https://dbp.fedr8.org) and starts conversion and quality checks on your site's computers. At some sites this happens automatically when the equipment finishes sending the files; otherwise, your technical contact starts it manually.

    The recordings stay on-site; the Hugging Face upload is separate. See the [Data Management Setup SOP](setup.md).

### Start with one session per stream

- **Index one representative session for each kind of data your site collects.** A stream is a kind of data, such as fMRI, MEG (including OPM-MEG), intracranial EEG (iEEG), task logs or toolbox outputs, physiological measurements, or OBS screen recordings. Use the same session for streams recorded together. Check that the files match by study ID, session, task, and run.
- **Check the BIDS files produced after `faire` indexes the session.** Indexing starts conversion on your site's computers. For example, scanner DICOMs are converted to NIfTI images and JSON files and organized in BIDS. GitLab then checks whether the converted files follow BIDS rules.
- **Index a sample of the task logs alongside the recordings.** If a task already produces a BIDS-compatible `_events.tsv` table, the conversion may just need to name it and put it in the right folder. Others need a script to turn their logs into that table, for example by turning button presses in a game's `events.jsonl` log into timed event rows. You can index the pilot logs before that script is ready. See the [event formatting guide](data-format.md).
- **Process the remaining sessions once a stream passes review.** If a stream fails, ask your technical contact to track the fix in Git and rerun the pilot before processing the rest of the stream.

## 2. Review the standard-format files

BIDS is the standard way DBP names and organizes recordings, task events, and the files that describe them.

- **Review the automated checks in GitLab with your QC reviewer.** Check warnings and review MRIQC for motion, artifacts, and missing brain coverage.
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
- **Ask for a small NeuralReport once a representative session is ready.** Your site or the DBP validation team can run it to check that the recordings and events work together.

??? note "When to run more NeuralReport checks"
    **Use the full report for submission review when it is available.** For games, start with button presses and rendered video where available, plus game events where logged. If DBP needs the uploaded files to run the report, label the package **pending central validation**. See the [NeuralReport SOP](neuralreport.md).

## 4. Check the exact files you'll upload { #external-transfer-checklist }

**Review the exact files in the upload folder with your QC reviewer.** Leave out any file you can't verify and note what was withheld.

- **Confirm that MRI images are defaced and the brain is intact.** Check surfaces and report images for visible facial features, too.
- **Remove participant identifiers, dates, and absolute recording times.** Use DBP study IDs only. Remove dates rather than shifting them. Check filenames, metadata, logs, reports, and media. Keep relative timing and TR.
- **Leave out recordings of participants' voices or faces.** Also omit eye-camera footage, even if embedded in another file. Brain recordings and behavioral measurements, such as button presses, gaze, and pupil size, can be included if they meet the rest of this checklist.
- **Keep task and gameplay videos silent unless they contain only audio played to the participant.** If you can't verify the full audio track, remove it. Never include room or microphone audio.
- **De-identify recordings before uploading them, even if they haven't been preprocessed.** You can upload BIDS-converted recordings before preprocessing once they meet this checklist. BIDS conversion alone does not remove faces, dates, or other identifying information.
- **Include only files needed for review and reuse.** Send the relevant recordings, matching task events, and QC reports. Leave out original exports, working folders, and caches.

## 5. Put the files in the right folders { #folder-layout }

- **Ask your technical contact to create a clean upload folder.** If you're including BIDS recordings before preprocessing, use the upload folder itself as the BIDS root. Put subject folders directly inside it, with `func/`, `meg/`, or `ieeg/` inside the subject or session folders. Use only the folders that apply; a pilot can use the same layout with fewer files. Never copy the whole scanner export, local data store, or processing folder.
- **Write a README that explains what's in the upload.** List the included sessions by study ID, what stayed on-site, and whether any streams or reviews are pending. Explain how companion files match the recordings. Don't include participant dates.

??? example "Example upload folder layout"
    ```text
    <your site's assigned bucket>/
      pilots/<batch-id>/          # early sample, if needed
      submissions/v001/           # first reviewed batch; use v002 for a correction
        README.md                 # what's included, what's missing, and how to use it
        manifest.tsv              # file list used to verify the upload
        participants.tsv          # one row per participant, even for processed-only uploads
        dataset_description.json  # identifies the BIDS root if sharing recordings before preprocessing
        phenotype/                # optional questionnaire measures
        sub-.../ses-.../func/      # de-identified BIDS fMRI and matching files, including eye tracking
        sub-.../ses-.../meg/       # de-identified BIDS MEG, including OPM-MEG, and matching files
        sub-.../ses-.../ieeg/      # de-identified BIDS iEEG and matching files
        stimuli/                  # files referenced by BIDS task events
        derivatives/fmriprep/     # processed fMRI and matching files
        extras/                   # optional non-BIDS companion files
          events/                 # event files when the matching BIDS recording stays on-site
          eyetracking/            # separate eye-tracking measurements
          physio/                 # pulse, breathing, or similar measurements
          stimuli/                # gameplay frames.h5 or other stimulus-only video
        qc/                       # cleaned quality checks, exceptions, and report status
    ```

??? note "Where to put task events and stimulus files"
    - **Keep BIDS task events beside their matching recordings.** For fMRI, put `_events.tsv` files and their JSON descriptions in `func/` beside the matching BIDS scans. Remove any facial features before sharing scans, even if the scans haven't been preprocessed. Put stimulus files in `stimuli/` at the BIDS root. If the event table uses a `stim_file` column, its paths start inside `stimuli/`. See the [BIDS events specification](https://bids-specification.readthedocs.io/en/stable/modality-agnostic-files/events.html).
    - **Use `extras/` for cleared companion files when the matching BIDS recording stays on-site.** In this upload layout, put event tables and JSON descriptions in `extras/events/` and any needed stimulus files in `extras/stimuli/`. This is a companion folder in the upload layout, not a standard BIDS folder. Keep the original BIDS event filenames. Explain how they match the processed runs and check that the references work from the upload copy.

??? note "Where to put the participant list and questionnaire data"
    - **Include `participants.tsv` even if you upload only processed data.** Put it beside the upload README. If you include BIDS recordings before preprocessing, this is also the BIDS root, beside `dataset_description.json` and the `sub-.../` folders. BIDS [recommends `participants.tsv`](https://bids-specification.readthedocs.io/en/stable/modality-agnostic-files/data-summary-files.html#participants-file) with one row per included participant and a `participant_id` column for study IDs. Include de-identified fields such as `handedness` (e.g., `sub-db01`, `left`) when available and appropriate to share. Describe any extra columns in a `participants.json` file next to the table.
    - **Put any questionnaire measures you share in a separate BIDS assessment table.** The [Recruitment and Screening SOP](../recruitment.md#demographic-information) says what to collect, not what to upload. Use a [BIDS `phenotype/` table](https://bids-specification.readthedocs.io/en/stable/modality-agnostic-files/phenotypic-and-assessment-data.html) with the same `participant_id` values. For example, put [game familiarity](../recruitment.md#video-game-familiarity-assessment) in `phenotype/game_familiarity.tsv` at the upload root with a matching JSON file describing questions and units. Keep original forms and survey tokens on-site.

??? note "Where to put eye tracking, physiology, and gameplay video"
    - **Put eye-tracking measurements beside the matching BIDS run.** For fMRI, use `func/` with a `_physio.tsv.gz` table and matching `_physio.json`. See [BIDS eye tracking](https://bids-specification.readthedocs.io/en/stable/modality-specific-files/physiological-recordings.html#eye-tracking). If the matching BIDS run stays on-site, use `extras/eyetracking/` and describe the matching run and timing in the README.
    - **Put pulse and breathing measurements beside the matching BIDS run.** Use the [BIDS physiological recording format](https://bids-specification.readthedocs.io/en/stable/modality-specific-files/physiological-recordings.html), or `extras/physio/` if the matching BIDS run stays on-site. Preserve the timing needed to align the measurements to the run.
    - **Put stimulus-only gameplay or screen recordings in `extras/stimuli/`.** Keep rendered gameplay in `frames.h5`, separate from the event table; see the [event formatting SOP](data-format.md#games-gameplay). For OBS, use a copy showing only the task or game as presented, with no identifying overlays. Name the folder for the matching subject, session, task, and run, and explain the video timing in the README.

## 6. Upload, verify, and tell DBP

1. **Send neural recordings and their matching task events first.** This includes fMRI, MEG (including OPM-MEG), and iEEG, depending on what your site collects. For fMRI, prefer reviewed fMRIPrep outputs. If DBP needs an early check, send a pilot without waiting for streams that still need work, such as OBS video.
2. **Upload the reviewed folder to your site's assigned private bucket.** Find it in the [DBP Hugging Face bucket directory](https://huggingface.co/buckets/digital-brain-project). Ask your technical contact to help with large transfers.
3. **Verify the upload before telling DBP it is ready.** Compare the upload with the file list and download and open a representative run, its events, and its processed files. Tell DBP the exact bucket folder and version. Use a new version for corrections or additions.

## Embargo period and public release { #embargo }

**Keep the upload private until DBP coordinates public release.** Even an upload to your site's private DBP bucket on Hugging Face is an **external transfer**. During the embargo, only authorized DBP recipients may access the data. DBP will set the release date after the initial paper; June is tentative.

## Notes for the technical contact

??? note "Technical checks and transfer details"
    - **Check that the automated jobs ran for the session.** DataLad tracks files and processing history; `faire` and GitLab CI start jobs on the site's own runners. See [setup](setup.md) and [indexing](data-indexing.md). Before preprocessing, BIDS checks cover metadata, full files, and stream completeness. The `forbids` protocol check runs once the pilot configuration is in place. MRIQC is a preview for human review. The manual merge into `rawbids` `dev` triggers the configured derivatives, which have their own review.
    - **Verify run identity, timing, and the preprocessing results.** Follow [DBP naming](naming.md) and the [event format guide](data-format.md). Check field-map links, clock offsets and drift, dummy volumes, and, for games, episode times, button labels, and stimulus alignment. Use the pinned [fMRIPrep settings](preprocessing.md). Confirm the anatomical reference and output spaces; check volume counts, TR, confound rows, masks, registration, and surfaces. Record input versions, tools, settings, and output spaces.
    - **Check metadata and references in the actual upload copy.** Review headers, file timestamps, sidecars, reports, and embedded media. A BIDS pass is not an anonymization check. Keep brain-masked images in the derivative dataset and preserve derivative metadata. Validate each BIDS dataset separately, excluding upload-only files such as `manifest.tsv`, `extras/`, and `qc/` from BIDS validation. Export real files, not DataLad pointers or links to local storage.
    - **Preview the bulk transfer and verify the uploaded files.** Use [`hf buckets sync --dry-run`](https://huggingface.co/docs/hub/en/storage-buckets#syncing-directories) on the clean export, review the planned paths, then sync without `--delete`. Put relative paths, byte sizes, and SHA-256 checksums in `manifest.tsv`. Check paths and sizes for the full upload and verify downloaded checksums for the pilot and a representative sample of a larger submission.
