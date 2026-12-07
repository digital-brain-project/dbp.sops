# Eye tracking { #acquisition-eye }

Eye movements are recorded with an SR Research EyeLink, driven by the **eyelink-track**
toolbox (the `eyelink_track` folder of DBP_Welcome). It has two programs:

| Program | What it does | File it saves |
|---|---|---|
| `eyetrack_calibration` | opens the tracker's setup screen for the camera setup, the calibration and the validation, then records until you press Enter in its terminal | `sub-<subject>_ses-<session>[_task-<task>]_run-<run>_eyetrack.edf` |
| `eyetrack_record` | records one run with the calibration the tracker already has; the scanner's trigger is time 0 of the file | `sub-<subject>_ses-<session>_task-<task>_run-<run>_eyetrack.edf` |

In a session script, the calibration is a run of its own, and every other run is wrapped
in `with_recording`, which starts and stops `eyetrack_record` around it. Both are shown in
[Session design](session-design.md#calling-the-eyetracker-code).

Mounting the eye tracker in the scanner and starting its computer are part of the
[MRI setup](collection/mri-setup.md#scan-room).

## When to calibrate { #when }

- At the start of the session, once the participant is in position.
- Again during the session: the [session design rules](session-design.md#5-rules-of-session-design)
  plan one calibration run every 20 minutes.

## Calibration { #calibration }

The calibration run of a session script looks like this (add `--photodiode` for MEG, not
for fMRI):

```bash
uv run --directory "$EYETRACKER_PATH" --no-sync python eyetrack_calibration.py \
    --subject sub-XX01 --session 001 --run 01 --screen 1
```

`--run` numbers the calibrations of the session: 1, then 2 for the next one. Give each one
its own number, because a file with the same name is replaced without a warning.
`--screen` is the participant's screen, and `--directory` the folder where the file is saved.

What happens:

1. The participant's screen shows "Waiting for the start trigger...". The program waits
   for the start key or for a TTL pulse on the parallel port, whichever comes first.
   The start key is `START_KEY` in eyelink-track's `config.py`: `t` unless your site's
   settings change it. Escape cancels the calibration, and nothing is recorded.
2. The tracker's setup screen opens on the participant's screen, with the camera image.
3. You adjust the camera image, calibrate and validate (the steps below).
4. When you leave the setup screen, the window closes and the recording starts.
5. Press Enter in the terminal to stop that recording. The file is copied from the
   tracker's computer and saved.

By default the calibration and the validation show five targets, one at a time: the center,
top, bottom, left and right of the screen (`CALIBRATION_TYPE = "HV5"` in `config.py`;
`"HV9"` is a 3 × 3 grid).

### Steps at the scanner { #steps }

!!! info "Source and status"
    These steps and threshold values are the ones the Boston College team uses. The other
    sites have not reviewed them yet.

One person is in the scan room with the participant, and the operator is in the control room.

1. Tell the participant to follow the dot that will appear on the screen.
2. In the scan room, adjust the eye tracker's camera, with the operator telling you about
   the image quality and the focus.
3. Operator: start the session. Its first run is the calibration.
4. Press the start key (at Boston College, `5`, the key the scanner's trigger sends).
5. Adjust the thresholds:

    | Key | Changes | Boston College's values |
    |---|---|---|
    | ↑ ↓ | the pupil threshold | between 75 and 90 |
    | + − | the corneal reflection (CR) threshold | not above 230 |

    For a participant who wears glasses, try *Auto Threshold* first.

6. Press **C** to start the calibration. Press Enter (or Space) when the participant is
   fixating the dot.
7. When the calibration is done, press **V** to validate: the dots appear again. Press
   Enter or Space again if it does not move on.
8. After the validation, press **O** (the letter) to start recording. The window closes.
9. Click on the terminal that runs the session, and press Enter. The first task run then
   starts with the eye tracker recording: the top right corner of the eye tracker's
   screen says *Record*.

## To be defined

- [ ] The validation error that is accepted (average, and worst point).
- [ ] Whether to calibrate again after a break in which the participant came out of the scanner.
