# Common cognitive tasks { #cognitive-tasks }

## Overview

For phase 1 (10h of data: 5h of tasks + 5h of games), the following 4 cognitive tasks have been selected:

- **WCST** – Wisconsin Card Sorting Test
- **VCST** – Verbal Card Sorting Test
- **ARC** – Abstraction and Reasoning Corpus (ARC-AGI-1)
- **Syllogisms** – Syllogistic Reasoning

Please note that the total of 5h is reached counting about 77 minutes of [MTB](mtb-instructions.md) and 30 minutes of [retinotopy](retinotopy.md).

!!! warning "Practice before the scan is necessary"

    Every participant must do the practice session before their first scan session.
    It can be done on the day of that scan or a few days before. See [Practice](#practice).

## Tasks for phase 1 at a glance

| Task | # runs | Run length (min) | Total time (min) | Can collect more? | References |
| --- | ---: | ---: | ---: | --- | --- |
| [Wisconsin Card Sorting Test (WCST)](#wcst) | 6 | 7 | 42 | supports up to 10 runs | [Wikipedia: WCST](https://en.wikipedia.org/wiki/Wisconsin_Card_Sorting_Test) |
| [Verbal Card Sorting Test (VCST)](#vcst) | 6 | 7 | 42 | supports up to 10 runs | — |
| [ARC](#arc) | 8 | 7 | 56 | supports up to 10 runs | [ARC-AGI-1](https://arcprize.org/arc-agi/1) |
| [Syllogisms](#syllogisms) | 8 | 7 | 56 | supports up to 10 runs | [Lampinen et al. (2024), *PNAS Nexus*](https://academic.oup.com/pnasnexus/article/3/7/pgae233/7712372) |


## Set up a computer
**With a rig file**

Once rig setup is done, rig file and controls file will be given to run.py as an argument.

- {task}.json : keyboard key mapping. 1234 are default
- {task}_xbox.json : xbox controller for practice. LRYX is default, but ABYX can be used if LR are broken.
- {task}_GMPD3.json : scanner gamepad. LRYX is default, but ABYX can be used if LR are broken.

**Without a rig file:** set up config.py. 
<br>Some variables will be set for once, and the other variables will be changed for every session.

Initial Setup <br>
- key settings: response keys, trigger key, read done, and gamepad buttons <br>
- display settings: window size, full screen, screen number <br>
- screen settings: resolution, physical width, distance <br>

Change every session <br>
- subjectID <br>
- session number

## How to run

**With a session script**

Complete session script with correct run, subject, session, input, rig, control, data-dir, and task (format below)
```
cd dbp_cog_fmri && uv run python run.py WCST --subject "$SUBJECT" --ses $SES --input gamepad --run 1 --rig "$RIG" --controls ./controls/wcst-GMPD3.json WCST
```

**Without a session script**

Set the current directory to dbp_cog_fmri

```
uv run run.py [-h] --run RUN [--subject SUBJECT] [--session SESSION]
              [--input {buttonbox,gamepad,keyboard}]
              [--rig RIG --controls CONTROLS] [--data-dir DATA_DIR]
              {ARC,VCST,WCST,syllogism}
```

| Argument | Description |
|---|---|
| `task` | Task to run: `ARC`, `VCST`, `WCST` or `syllogism`. |
| `--run` | **Required.** Run number, 0-10 (e.g. `1` or `01`). Selects `resources/{task}_stimuli_run{NN}.csv`. |
| `--subject` | Subject ID. If given, the confirmation dialog is skipped. Default: `subject` in `config.py`. |
| `--session` | Session (e.g. `01`). Default: `session` in `config.py`. |
| `--input` | Response device: `keyboard`, `gamepad` or `buttonbox`. Default: `keyboard`. |
| `--no-instructions` | Optional. Skip the task instruction screen |
| `--rig` | Rig config JSON (from `fmri-gym`). Overrides the screen and trigger settings in `config.py`. Recommended way to configure a setup. Must be used together with `--controls`. |
| `--controls` | Control file (from `controls/`) defining the button mapping. Must be used together with `--rig`. |
| `--data-dir` | Where to save output. See "Where data is saved". |

If `--subject` is not given, a dialog opens to confirm subject ID, session and run before the task starts.

Output location, in order of priority:

1. `--data-dir`, if given.
2. `<data_root>/dbp_cog_fmri`, if `--rig` is used and the rig file has a `data_root` (a relative one is taken from the folder you launch from, as fmri-gym does).
3. `../DBP_Welcome/data/dbp_cog_fmri`, if `--rig` is used and the rig file has no `data_root`. The path is relative to the folder containing `run.py`, not to the directory you launch from.
4. The task's own `data/` folder.

## Practice - General

Display [task instruction slide](https://docs.google.com/presentation/d/1ZqmremBHlgAy0mB8CXtOEJFRIBrvkcHJFr4xnJkqyGw/edit?usp=sharing) to the participant and explain the task. Each slide includes task instructions and example screens to help the participant understand the task procedure You can either read the instruction aloud or let the participant read the instruction. Afterward, You will ask the participant to explain the instructions in their own words to confirm their understanding. For syllogism, there is an additional logic introduction step to ensure that the participant understands how to approach the problems. 

Once task introduction is completed, you will ask the participant to do a practice run (run#=0). Each practice will take 7 minutes (same as the run duration) to complete.

Click below for practice manual for each task: <br>
[WCST](#wcst-practice) <br>
[VCST](#vcst-practice) <br>
[ARC](#arc-practice) <br>
[Syllogism](#syllogism-practice)


## Tasks

### WCST – Wisconsin Card Sorting Test { #wcst }

| Card Screen | Feedback(correct) | Feedback(incorrect) |
|---|---|---|
| <img src="assets/cogtask/images/wcst-card.png" width="350">  | <img src="assets/cogtask/images/feedback-correct.png" width="300">  | <img src="assets/cogtask/images/feedback-incorrect.png" width="300">  |

- **Runs & duration:** 6 runs × 7 min = 42 min (supports up to 10 runs)
- **Practice:** run 0
- **Runs:** run 01~10
- **Conditions:** color, shape, number
- **Button mapping:** ABYX
- **Translation / site notes:** No translation needed
- **References:** [Wikipedia: Wisconsin Card Sorting Test](https://en.wikipedia.org/wiki/Wisconsin_Card_Sorting_Test)

#### Practice { #wcst-practice }

**Instruction:** I want you to match a given card displayed on the bottom of the screen with one of four cards displayed on the top. Those four cards would not be changed, and only the card on the bottom would be changed for each trial. Possible matching rules are: color, shape, and number. Matching rule will not be announced and can be changed after a few trials. You would see the feedback whether your answer was "right" or "wrong", and you need to figure out the rule based on the feedback on your button press. Press, ‘A’, ‘B’, ‘Y’, ‘X’  to select the card from left to right.

```
cd dbp_cog_fmri

#modify subject, session, rig path for practice run

#keyboard 
uv run run.py WCST --run 00 --subject sub-GT01 --session 01 \
    --rig path/to/rig.json --controls controls/wcst.json

#xbox controller 
uv run run.py WCST --run 00 --subject sub-GT01 --session 01 \
    --rig path/to/rig.json --controls controls/wcst_xbox.json --input gamepad
```

### VCST – Verbal Card Sorting Test { #vcst }

| Card Screen | Feedback(correct) | Feedback(incorrect) |
|---|---|---|
| <img src="assets/cogtask/images/vcst-card.png" width="350">| <img src="assets/cogtask/images/feedback-correct.png" width="300"> | <img src="assets/cogtask/images/feedback-incorrect.png" width="300">|

- **Runs & duration:** 6 runs × 7 min = 42 min (supports up to 10 runs)
- **Practice:** run 0
- **Runs:** run 01~10
- **Trial feedback:** Yes
- **Conditions:** word length, starting letter, semantic categories(name/animal/food/nonword)
- **Button mapping:** ABYX
- **Translation / site notes:** *TBD* (check local language translation)
- **References:** *TBD*

#### Practice { #vcst-practice }

**Instruction:** I want you to match a given card displayed on the bottom of the screen with one of four cards displayed on the top. Those four cards would not be changed, and only the card on the bottom would be changed for each trial. Possible matching rules are: word length, starting letter, and semantic categories. Matching rule will not be announced and can be changed after a few trials. You would see the feedback whether your answer was "right" or "wrong", and you need to figure out the rule based on the feedback on your button press. Press ‘A’, ‘B’, ‘Y’, ‘X’  to select the card from left to right.

```
cd dbp_cog_fmri

#modify subject, session, rig path for practice run

#keyboard
uv run run.py WCST --run 00 --subject sub-GT01 --session 01 \
    --rig path/to/rig.json --controls controls/vcst.json

#xbox controller
uv run run.py WCST --run 00 --subject sub-GT01 --session 01 \
    --rig path/to/rig.json --controls controls/vcst_xbox.json --input gamepad
```

### ARC – Abstraction and Reasoning Corpus { #arc }

| Example | Test Item |
|---|---|
| <img src="assets/cogtask/images/arc-example.png" width="350"> | <img src="assets/cogtask/images/arc-test.png" width="350">| 

- **Runs & duration:** 8 runs × 7 min = 56 min (supports up to 10 runs)
- **Practice:** run 0
- **Runs:** run 01~10
- **Conditions:** easy/medium/hard
- **Button mapping:** LR(default) for Accept/Reject. AB can be used as an alternative.  X for read done.
- **Translation / site notes:** No translation needed
- **References:** [ARC-AGI-1](https://arcprize.org/arc-agi/1)

#### Practice { #arc-practice }

**Instruction:** You will see two examples to figure out the pattern between input and output. Based on the pattern you identified, decide whether to accept or reject each test item. Press ‘L’ to accept, ‘R’ to reject. You have 5 seconds to view each example, and 10 seconds to answer. If you are done with viewing examples, you can move on by pressing button ‘X’. There is a 2 seconds minimum duration, so if you accidentally pressed the button before minimum duration, press again.

```
cd dbp_cog_fmri

#modify subject, session, rig path for practice run.

#keyboard
uv run run.py ARC --run 00 --subject sub-GT01 --session 01 \
    --rig path/to/rig.json --controls controls/arc.json

#xbox controller. change to ABYX if you use ABYX for scanner runs
uv run run.py ARC --run 00 --subject sub-GT01 --session 01 \
    --rig path/to/rig.json --controls controls/arc_xbox-LRYX.json --input gamepad
```

### Syllogisms – Syllogistic Reasoning { #syllogisms }

| Arguments screen | Query screen |
|---|---|
| <img src="assets/cogtask/images/syllogism-arguments.png" width="350"> | <img src="assets/cogtask/images/syllogism-query.png" width="350">|

- **Runs & duration:** 8 runs × 7 min = 56 min (supports up to 10 runs)
- **Practice:** run 0
- **Runs:** run 01~10
- **Trial feedback:** Yes
- **Conditions:** consistent/violate/neutral/nonsense ; valid/invalid ; simple/complex
- **Button mapping:** LR(default) for Accept/Reject. AB can be used as an alternative.  X for read done.
- **Translation / site notes:** *TBD* (check local language translation)
- **References:** [Lampinen et al. (2024), *PNAS Nexus*](https://academic.oup.com/pnasnexus/article/3/7/pgae233/7712372)

#### Practice { #syllogism-practice }

**Instruction:** You will see multiple phrases: two premises above a dashed line, and one conclusion below it. Your job is to decide whether the conclusion logically follows from the premises. Judge the logical validity of the argument, not whether the statements themselves are true or meaningful. Some arguments use nonwords, which have no meaning. Furthermore, an argument is valid only if the conclusion must necessarily be true given the premises. You have 20 seconds to read sentences. Press ‘L’ if the logic is valid, ‘R’ if logic is not valid.

**Logic Introduction:** Before beginning the Syllogism practice, introduce participants to the concept of logical validity.

An argument is **valid** if the conclusion necessarily follows from the premises, assuming that both premises are true. An argument is **invalid** if the conclusion does not necessarily follow from the premises, even when both premises are true. <br>

Emphasize that participants should evaluate the logical relationship between the premises and the conclusion, rather than whether the statements are factually true or plausible.

| Type | Premise 1 | Premise 2 | Conclusion |
|---|---|---|---|
| Valid | $(P \lor Q) \rightarrow \neg R$ | $P$ | $\neg R$ |
| Valid | $(P \lor Q) \rightarrow \neg R$ | $R$ | $\neg Q$ |
| Valid | $Q \rightarrow \neg R$ | $Q$ | $\neg R$ |
| Valid | $P \rightarrow \neg R$ | $R$ | $\neg P$ |
| Invalid | $\neg R \rightarrow (P \lor Q)$ | $\neg R$ | $Q$ |
| Invalid | $\neg R \rightarrow (P \lor Q)$ | $\neg P$ | $R$ |
| Invalid | $(P \land Q) \rightarrow \neg R$ | $R$ | $\neg Q$ |
| Invalid | $(P \land Q) \rightarrow \neg R$ | $P$ | $\neg R$ |

Let the participant solve 4 examples on the slide. If the participant answered incorrectly, walk through the right logic.

| Valid | Invalid |
|---|---|
|If P or Q, then not R. <br> P <br> not R|If P and Q, then not R <br> P <br> not R <br> - both P and Q should be true. presmise2 is not enough to make conclusion true.|
|If R, then not P <br> P <br> not R|If not R, then P or Q <br>not P <br> R <br> premise1 is equivalent to "if not P and not Q, then R". Therefore, presmise2 is not enough to make conclusion true.|

**Valid arguments**

- **Modus Ponens:** If $P$ implies $Q$, and $P$ is true, then $Q$ must be true.
- **Modus Tollens:** If $P$ implies $Q$, and $Q$ is false, then $P$ must be false.
- **Disjunction:** If $P \lor Q$ is true, at least one of $P$ or $Q$ must be true. Knowing that $P$ is true does not establish whether $Q$ is true or false.

**Invalid arguments**

- A conclusion that is only one possible outcome of the premises is not necessarily valid.
- When a premise contains a disjunction ($\lor$), knowing that the disjunction is true does not establish which individual alternative is true.
- When a premise contains a conjunction ($\land$), knowing that only one component is true does not establish that the other component is true.

**Important:** Remind participants that they should judge whether the conclusion *must* be true given the premises, not whether it *could* be true.


```
cd dbp_cog_fmri

#modify subject, session, rig path for practice run.

#keyboard
uv run run.py syllogism --run 00 --subject sub-GT01 --session 01 \
    --rig path/to/rig.json --controls controls/syllogism.json

#xbox controller. change to ABYX if you use ABYX for scanner runs
uv run run.py syllogism --run 00 --subject sub-GT01 --session 01 \
    --rig path/to/rig.json --controls controls/syllogism_xbox-LRYX.json --input gamepad
```


## During a run

Before each run starts, following screens will be displayed to remind the task. 

1.  Start screen <br>
<img src="assets/cogtask/images/start_screen.png" width="350"> 
<br>
Each run will start with "Starting {Task Name}". Press space to start the run.

2. Task / Controller screen (5s) <br>
<img src="assets/cogtask/images/reminder.png" width="350"> 

3. Task instruction (min 2s) <br>
<img src="assets/cogtask/images/task-instruction.png" width="350"> 
<br>
The task instruction will show up. (can turn off with --no-instructions)

4. Button press practice <br>
<img src="assets/cogtask/images/buttonpress-practice.png" width="350"> 

After these stages, the screen will move on to "Waiting for Scanner" screen. Once the script receives a trigger signal, cross will be displayed for 10s (initial fixation).

Each run is 7 minutes (420s), and after the run ends, score and average RT will be shown for 10s.

Press esc key if you want to quit. 

All behavioral data and log will be saved under /{task directory}/data
