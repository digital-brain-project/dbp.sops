# Session log { #session-log }

The task programs log what they ran. They do not log why a run was stopped, that a break
was taken, or that the projector flickered. Only the people in the room can write that
down, and without it a run can be impossible to interpret months later.

Two records are kept by hand: notes during the session, and one table of every recorded
run, filled in after it.

!!! warning "These records stay at your site"
    A filled-in log names participants and session dates. Keep it in your site's own
    storage. This website and its repository are public: only the blank template belongs here.

## During the session: the lab notebook { #lab-notebook }

!!! info "Source and status"
    This is what the Boston College team writes down during its fMRI sessions. The other
    sites have not reviewed it yet.

- When the participant arrives: the participant and the **session number**.
- During the scan, as it happens: the run numbers, the repeats, the tasks and games, the
  breaks, and anything unusual.

The task pages say what else to note for their runs, for example the block order of the
[multi-task battery](../mtb-instructions.md#scan-session-checklist).

## After the session: the recording tracker { #recording-tracker }

The recording tracker is a spreadsheet with one row per recorded run. It answers, at any
time, how many hours each participant has of each task.

**Template:** [DBP_recording_tracker.xlsx](../assets/templates/DBP_recording_tracker.xlsx).
It is the tracker the Boston College team uses, emptied. Each site keeps its own copy. The
template has one example row: delete it, and the example participant and task on the
*Summary* sheet, before you start.

### The *Runs* sheet

After each session, add one row per recorded run at the bottom.

| Column | What goes in it |
|---|---|
| Date | the date of the session, as `2026-01-15` |
| Subject | the participant's label, as `sub-XX01` ([Naming conventions](../naming.md)) |
| Session | the session's label, as `ses-001` |
| Run | the run's number in the session: 1 for the first run played, 2 for the second, and so on |
| Modality | `fMRI`, `MEG` or `behavioral` (a list to choose from) |
| Family | `fmri-gym`, `MTB` or `CogTasks` (a list to choose from) |
| Task | the run's task, written the same way every time, for example `rushhourAll`, `mtbSetA` or `wcst` |
| Minutes | how long the run lasted, in minutes |
| Eye tracking | `yes` or `no`: whether the run has an eye-tracking recording |
| OBS video | `yes` or `no`: whether the run has a screen recording |
| Notes | anything from the lab notebook that concerns this run |

A practice session is logged in the same way, with the modality `behavioral`.

### The *Summary* sheet

The *Summary* sheet is computed from the *Runs* sheet. Type only in these places:

- **Modality** (the yellow cell): what the two tables count, `all`, `fMRI`, `MEG` or `behavioral`.
- **A new participant**: type the label in the first empty row of the first table.
- **A new task**: type its name in the first empty row of the *Minutes per task* table,
  exactly as it is written in the *Runs* sheet.

The first table gives, for each participant: the number of runs, the hours recorded in
total and for each family, the share of the recorded time that has eye tracking and a
screen recording, and the date of the last session. The second table gives the minutes of
each task for each participant.

The formulas read the *Runs* sheet down to row 2000, and have room for 12 participants and 40 tasks.
