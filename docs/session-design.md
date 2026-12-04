# Session design { #session-design }

Each time a participant steps into the scanner (regardless of modality), we talk of a **session**.
Across sites, session length is not necessarily harmonized: a session may last one hour, two hours or even longer. Nevertheless, a session is made up of the succession of tasks. Each presentation of a task is called a **run** henceafter.

In this page, you will find informations about:

1. How a session is defined in the Digital Brain Project
2. Where to find sessions to run your experiment
3. How to run these sessions during your experiment
4. How to design your own sessions
5. The rules behind the session designs


## 1. Session definition in the Digital Brain Project

A session is entirely described through a script. It defines two parts: first, the session-level informations, second, the run-level informations (what you actually want to run!). We describe hereafter the syntax and the code for such a session. Note, however, that we don't advise this code be written by hand, as errors can happen relatively quickly; we advise instead to rely on our session_scheduler for this job (see How to design your own sessions for that).

### Session-level information

The session-level information is all that is shared and required for your session to be properly defined, namely:
- The paths to your own toolboxes and codebases (where the fmri_gym, dbp_mtb, dbp_meg, eyelink calibrations live): these are the programs that will run over a session
- The path to your rig file relative to your fmri_gym installation: your rig file specifies fully your experimental setup
- Where your session output data (behavioural and eyetracker only, not fMRI/MEG!) should be saved
- Your subject name
- Your session number

As such, the header of a session script encompassing these informations looks like:
```bash
#!/bin/sh
# fmri-gym session: one line per run, in order.
set -e
FMRI_GYM_PATH=/some/path//DBP_Welcome/fmri_gym
DBP_MTB_PATH=/some/path//DBP_Welcome/dbp_mtb
DBP_MEG_PATH=/some/path//DBP_Welcome/dbp_meg
EYETRACKER_PATH=/some/path//DBP_Welcome/eyelink_track
DATA_DIR=/some/path/DBP_Welcome/scheduler/output
SESSION_DIR=/some/path/DBP_Welcome/scheduler/data/sub-template/ses-03
SUBJECT=sub-template
RIG=configs/examples/rigs/laptop.json
SES=${1:-003}

with_recording() (  # DIR ARG... -- TASK...: run TASK once the recorder (given ARG...) is armed; stop it when TASK ends
  log=$1/eyetracker.log; mkdir -p "$1" && : >"$log" || exit; shift
  (k=; for a; do shift; [ "$a" = -- ] && k=1; [ "$k" ] || set -- "$@" "$a"; done   # ARG... only
   exec uv run --directory "$EYETRACKER_PATH" --no-sync python eyetrack_record.py --run-simultaneous "$@") >"$log" 2>&1 & rec=$!
  for a; do shift; [ "$a" = -- ] && break; done                                      # TASK... only
  trap 'kill $rec 2>/dev/null; wait $rec' EXIT; trap exit TERM INT
  until grep -qF 'Waiting for the trigger' "$log"; do
    kill -0 $rec 2>/dev/null || { echo "[recording] ended before it was ready:"; cat "$log"; exit 1; }; sleep 0.2
  done
  "$@"
)
```

The `with_recording` function is a utility function to start the Eyelink eyetracker recording along with a program. You don't have to worry about why it looks this way, but if writing your own session, make sure to include it!

### Run-level information

All runs are to be put in a dedicated run section. After the session-level information described just above, you should signal in the script through a comment that you are entering the RUN section. This is useful for the programs that can run such scripts automatically for you. Your script should thus look like this (remark the `#RUN`comment at the end!):
```bash
#!/bin/sh
# fmri-gym session: one line per run, in order.
set -e
FMRI_GYM_PATH=/some/path//DBP_Welcome/fmri_gym
DBP_MTB_PATH=/some/path//DBP_Welcome/dbp_mtb
DBP_MEG_PATH=/some/path//DBP_Welcome/dbp_meg
EYETRACKER_PATH=/some/path//DBP_Welcome/eyelink_track
DATA_DIR=/some/path/DBP_Welcome/scheduler/output
SESSION_DIR=/some/path/DBP_Welcome/scheduler/data/sub-template/ses-03
SUBJECT=sub-template
RIG=configs/examples/rigs/laptop.json
SES=${1:-003}

with_recording() (  # DIR ARG... -- TASK...: run TASK once the recorder (given ARG...) is armed; stop it when TASK ends
  log=$1/eyetracker.log; mkdir -p "$1" && : >"$log" || exit; shift
  (k=; for a; do shift; [ "$a" = -- ] && k=1; [ "$k" ] || set -- "$@" "$a"; done   # ARG... only
   exec uv run --directory "$EYETRACKER_PATH" --no-sync python eyetrack_record.py --run-simultaneous "$@") >"$log" 2>&1 & rec=$!
  for a; do shift; [ "$a" = -- ] && break; done                                      # TASK... only
  trap 'kill $rec 2>/dev/null; wait $rec' EXIT; trap exit TERM INT
  until grep -qF 'Waiting for the trigger' "$log"; do
    kill -0 $rec 2>/dev/null || { echo "[recording] ended before it was ready:"; cat "$log"; exit 1; }; sleep 0.2
  done
  "$@"
)

#RUN

```

We are now ready to include our runs. Each run is a single line of code. 
A run itself can be decomposed in two types of runs: eyetracker calibration, where only the eyetracker needs to run and no other program; and all other applications (tasks, video games, localizers), where the eyetracker should record eye movements during the application execution. Because they serve different purposes, they are called differently.

#### Calling the eyetracker code

The eyetracker can be called with the following line:
```bash
mkdir -p "$SESSION_DIR/blocks/01_eyetrack_calibration_meg" && uv run --directory "$EYETRACKER_PATH" --no-sync python eyetrack_calibration.py --subject sub-template --session 03 --run 01 --photodiode --screen 1  # scheduler: {"task": "eyetrack_calibration_meg", "duration_s": 120.0, "parameters": {"run": "next", "photodiode": true, "screen": 1}}
```

Remark that the important call is the one on `uv run python eyetrack_calibration.py`. If using MEG, you should include the `--photodiode`, but not if doing fMRI!

#### Calling a task

Tasks can be in various languages (Python and Go at the moment), and may have different syntaxes and arguments. Here is an example, calling fmri-gym:
```bash
(with_recording "$SESSION_DIR/blocks/06_fmrigym_aigamestore" --subject sub-template --session 3 --run 1 --task fmrigymAigamestore --directory "$DATA_DIR/sub-template/ses-3" -- uv run --directory "$FMRI_GYM_PATH" --no-sync nigym play --curriculum configs/curricula/aigamestore/game8-GMPD3-ABXY-nav.json --subject "$SUBJECT" --ses "$SES" --run 1 --rig "$RIG" --duration 585 --resume)  # scheduler: {"task": "fmrigym_aigamestore", "duration_s": 600.0, "parameters": {"curriculum": "game8-GMPD3-ABXY-nav", "rig": "session rig", "play_to_end": false, "loop": true, "resume": true, "dummy_trigger": false, "skip_load_games": false}}
```
All tasks should begin (if wanting the eyetracker recording) by the `with_recording` commande. The next arguments serve to name the eyetracker output file that will be produced. The task to run starts after the `--`, in the present case: `uv run --directory "$FMRI_GYM_PATH" --no-sync nigym play --curriculum configs/curricula/aigamestore/game8-GMPD3-ABXY-nav.json --subject "$SUBJECT" --ses "$SES" --run 1 --rig "$RIG" --duration 585 --resume --loop`.

*Note: The comments afterwards are relevant to the session_sheduler, but we don't advise you write them out if you write your session by hand.*

As you can see, a generic run call is really comprised of two parts, separated by a `--`: first, the `with_recording` arguments for the eyetracker, and second the command to run the desired task run itself. Should you wish to not run the eyetracker at all, you can thus take only what happens after the `--` and run it of course.

## 2. Where to get sessions to run your experiment

Writing sessions can be tedious, and for the first piloting phase we have designed sessions to be used. You can find them in the [DBP_sessionTemplate repository](https://github.com/digital-brain-project/DBP_sessionTemplate/tree/main), sorted in MEG and MRI. Before running them, we advise you to open them up in our session scheduler, so that you may specify your subject name, session number, rig to save your actual runnable session (as well as double check any parameter which may be off somewhere!).

For each modality, there are six sessions available, number 01 to 06. You may notice three files each time:

![Session fileypes: a given session has three files, with extensions .pdf, .json and .sh](assets/images/session_filetypes.png)

The .json is merely a convenience function for the session_scheduler. The .pdf allows you to visualize the session planned in a visual format that is more legible to humans.
The .sh, lastly is...Your bash script to run and use!

## 3. How to run your sessions during your experiment

There are really three ways you may run your experiment:
- By hand, using the bash scripts or a terminal to execute individual lines (not recommended as it can be error prone)
- Using the session-menu
- Using the session_scheduler itself

Whether to choose from one or the other is a matter of taste. In both cases, you will need to provide a script, where your paths are adequate, otherwise the programs won't execute properly. For this, we advise you to first open the session_scheduler, through `uv run python main.py` in the session_scheduler folder, and enter your participant name and session number. You can then click on the `load template` button to get your session of interest loaded, and then revise the design in the scheduler.

Pay attention to button bindings (curriculum for games, controls/ for other tasks)! You should change it in accordance to whatever you are using on your site, although the preference is to use Current Design's gamepad!

Once you're happy with your changes, you can save them and use the resulting script externally with session-menu or a terminal OR click "Start recording" from the session_scheduler itself. Clicking blocks will then play the clicked blocks directly, allowing you to run the task.


## 4. How to design your own sessions

There are two ways we advise: a manual way, which consists in starting up the session scheduler and drag-and-dropping blocks of interest until you get the session you want, and an algorithmic way.

The algorithmic way consists in specifying what tasks you want, how many repetitions, their duration, how many times a given task may appear at minimum and/or maximum (or neither) within a session, the length of a typical session and how many sessions you want in total. From these specs, you can then execute `uv run python -m scheduler_solver.cp_sat_solver` and a solver will try to match your requirements.

### How to adapt my sessions as I am running them?

The solver can also take JSON files, specifying what you already ran.
You can specify your session lengths, as well as additional rules, and (most importantly), the tasks already ran so far by your acquisitions like so:
```json
{
    "modality": "MEG",
    "planned_sessions": 6,
    "remaining_sessions": 3,
    "session_max_duration_min": 105,
    "min_repetitions_per_session": {
        "MEG-eye-movements": 1
    },
    "max_repetitions_per_session": {
        "Baba Is Auto -all": 1,
        "AI GameStore -game1": 1,
        "AI GameStore -game4": 1,
        "AI GameStore -game7": 1,
        "AI GameStore -game8": 1
    },
    "task_progress": {
        "Rush Hour -all": {"target_total_runs": 12, "slot_duration_in_minutes": 10, "runs_done": 5},
        "MEG-WCS": {"elapsed_minutes": 10},
        "MEG-ARC": {"runs_done": 1}
    }
}
```
The fields are all optional: not specifying a task simply means it wasn't yet ran. You can thus with this file alter the desired number of runs for a task (with target_total_runs), the length of one slot (with slot_duration_in_minutes), and most importantly specify either the number of runs done so far (with runs_done) or the total time spent in the task so far (with elapsed_minutes).

Assuming the JSON above is named mysubject_progress.json, you can then run:
`uv run python -m schedule_solver.cp_sat_solver --name sub-XX --progress-file mysubject_progress.json`

It will thus generate for you new files for sessions 4 through 6 for that specific subject.


## 5. Rules of session design

The rules currently being implemented by the solver are:

1. There should be if possible at least one game per session
2. Tasks should be distributed evenly across sessions
3. Baba is Auto and AI Gamestore games may happen at most once per session
4. A task should not be placed consecutively to itself within a session
5. Every 20 minutes, there should be an eyetracker calibration run
6. Task sequences both within session and across sessions should not repeat too much to avoid order effects
7. (MEG only) Retinotopy and eye-movement localizers should never be next to each other to avoid participant fatigue