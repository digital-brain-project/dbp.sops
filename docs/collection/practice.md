# Practice session { #practice }

Every participant learns the tasks outside the scanner before their first scan session,
on the same day or a few days before. In the scanner there is no time to learn a task.

## What to practice { #what }

| Part | How | Length |
|---|---|---|
| Multi-task battery | the 12 practice runs: [Multi-task battery, Practice](../mtb-instructions.md#practice) | 45 to 60 minutes |
| Cognitive tasks | run 0 of each task, after its instructions: [Common cognitive tasks, Practice](../cognitive-tasks.md#practice-general) | 7 minutes for a whole run |
| Video games | to be defined | |

Those two pages have the text to read to the participant before each task. The multi-task
battery page also gives the score to look for after each practice run.

## One script for the whole practice { #script }

DBP_Welcome has a session script that plays the practice runs one after the other:

```bash
cd DBP_Welcome
SUBJECT=sub-XX01 sh configs/examples/sessions/practice.sh
```

It plays the 12 practice runs of the multi-task battery, then run 0 of WCST, VCST and ARC.
The syllogism task is not in it: start its practice with the command on the
[cognitive tasks page](../cognitive-tasks.md#syllogism-practice).

- Before each run, the terminal shows the run's name and waits. Read the task's
  instructions to the participant, then press Enter to start the run. `s`, then Enter,
  skips it.
- After each run, press Enter to go on, or `a`, then Enter, to play the run again.
- A run of a cognitive task lasts 7 minutes. CTRL+RETURN ends it before that.

The script plays on a laptop with an Xbox controller, with the buttons that the two task
pages name: the back triggers for the multi-task battery and ARC, and A, B, Y, X for WCST
and VCST. To practice with other buttons, copy the script and change its `--controls`
files ([Response buttons](../acquisition-other.md#response-buttons)). To use another
[rig file](../acquisition-other.md#rig-file) than its default, add `RIG=<rig file>` before `sh`.

## After the practice { #after }

- [ ] Copy the participant's data to your site's storage ([After the session](post-session.md)).
- [ ] Add the practice runs to the [recording tracker](session-log.md#recording-tracker),
      with the modality `behavioral`.

## To be defined

- [ ] The practice of the video games.
- [ ] How long the practice of each cognitive task lasts: the whole 7-minute run 0, or the
      2 minutes that the script's prompts ask for.
- [ ] The session label of a practice session. The script uses `ses-900`.
