# Multi-task battery { #mtb-instructions }

## Overview

The multi-task battery (MTB) is a set of short localizer tasks that are run together in the
same scanner runs. Each run has one block of every task condition, in a shuffled order, so
every run gives contrasts between all tasks. It is built on the
[MultiTaskBattery](https://github.com/DiedrichsenLab/MultiTaskBattery) package; the project's
tasks, stimuli and schedules are in the
[DBP_MTB repository](https://github.com/digital-brain-project/DBP_MTB).

There are two task sets. **Set A** (11 tasks, 18 conditions) is in use and described on this
page; **recommended: 8 runs per participant, 4 in each of two scan sessions**. **Set B** is planned for phase 2; its exact
format is to be finalized.

| Set A | Set B (planned) |
|---|---|
| Rest | Rest |
| Short movie | Short movie |
| Spatial working memory (easy, hard) | Spatial working memory (hard) |
| Reading (sentences, nonwords) | Episodic projection (past, present) |
| Theory of mind (false belief, false photo) | Semantic reasoning pictures (semantic, perceptual) |
| Visual search (hard) | 3D navigation (active) |
| Intuitive physics (stability, color) | Emotional voice processing (emotional, neutral) |
| Mental rotation (hard) | Reward processing (high stakes, low stakes) |
| Verbal working memory (hard) | High-level vision (faces, bodies, scenes, objects) |
| Motor (left index, right index, feet, tongue) | |
| Action observation (knot tying) | |

!!! warning "Practice before the scan is necessary"

    Every participant must do the practice session before their first scan session.
    It can be done on the day of that scan or a few days before. The scanner runs move
    from task to task every half minute, with no time to learn a task in the scanner.
    See [Practice](#practice).

Software and setup are described in the repository README:

- [Installation](https://github.com/digital-brain-project/DBP_MTB#1-install) (Docker on Linux, or Python on Windows, macOS or Linux)
- [Configuring constants.py](https://github.com/digital-brain-project/DBP_MTB#2-configure-constantspy)
- [Button responses](https://github.com/digital-brain-project/DBP_MTB#3-button-responses)
- [Imaging session](https://github.com/digital-brain-project/DBP_MTB#4-imaging-session)
- [Output](https://github.com/digital-brain-project/DBP_MTB#5-output)
- [Practice-run menu](https://github.com/digital-brain-project/DBP_MTB#6-practice-run-menu)

The rest of this page is the set A guide for the people running the sessions.

## Set A at a glance

| Scanner runs | Per run | Blocks per run | Block orders |
|---|---|---|---|
| 8 (recommended: 4 per scan session, 2 sessions) | 574 s (9 min 34 s) | 18 | 4 |

One run (574 s): 5 s fixation (scanner settles), then 18 blocks, each = 5 s instruction
screen + the task (15 to 32 s), then 10 s fixation at the end (to capture the HRF of the last task).

- **Practice, then two scan sessions:** first the 12 practice runs on a practice laptop
  (`set_a_practice`). Then the 8 scanner runs (`set_a`), recommended as **4 runs per scan
  session over two sessions**: runs 1 to 4 in session 1, runs 5 to 8 in session 2 (about 40 min
  of MTB each). Every scanner run has one block of each of the 18 conditions
  (see [The 18 task blocks](#the-18-task-blocks)).
- **Block order:** in every run the 18 blocks come in a shuffled order. A block order is one
  fixed version of that shuffle for all 8 runs (run 1 shuffled one way, run 2 another, ...).
  There are 4 versions (orders 1 to 4): same stimuli, different block order.
- Each participant gets one block order, in rotation at your site: 1st participant order 1,
  2nd order 2, 3rd order 3, 4th order 4, 5th order 1 again. Use the same block order for all
  8 runs, however they are split across sessions.
- The run starts on the scanner's first trigger. Set the scanner to collect 574 s:
  volumes = 574 / TR (TR 1 s = 574 volumes, TR 2 s = 287).

## The 18 task blocks

Scanner runs: every run has these 18 blocks, in a different order (574 s).

| Task | Conditions (one block each) | Block | Buttons |
|---|---|---|---|
| Reading | sentences, nonwords | 30 s | RIGHT when the hand appears |
| Grid | easy, hard | 30 s | LEFT left, RIGHT right |
| Story | false belief, false photo | 30 s | LEFT true, RIGHT false |
| Search | hard (8 shapes) | 30 s | LEFT L present, RIGHT absent |
| Tower | stability, color | 32 s | LEFT green / blue, RIGHT red / yellow |
| Rotation | hard | 30 s | LEFT same, RIGHT mirror |
| Numbers | hard (8 numbers) | 30 s | LEFT left, RIGHT right |
| Motor | left index, right index, feet, tongue | 15 s each | index: press LEFT or RIGHT with the circle (not scored); feet, tongue: none |
| Movie | romance clip, no sound | 30 s | none |
| Knot | hands tying a knot | 15 s | none |
| Rest | fixation cross | 30 s | none |

Answers are given with the two index fingers: LEFT (button 2) and RIGHT (button 3). Tasks
with an answer show a green check or red cross after each trial.

## Set up a computer (once)

Follow the README in the repository: <https://github.com/digital-brain-project/DBP_MTB>.
It covers both routes, Python (Windows, macOS, Linux) or Docker (Linux): installing the
software, downloading the stimuli (`mtb fetch`) and creating `constants.py`.

Already set up before? Get MTB 1.4.6. Python: `pip install MultiTaskBattery==1.4.6` inside
the activated environment. Docker: `docker pull ghcr.io/diedrichsenlab/multitaskbattery:1.4.6`
(nothing to activate). Then make `constants.py` again from `constants_template.py`.

Settings in `constants.py`:

- `setup`: laptop `'keyboard'` or `'gamepad'` (Xbox); scanner `'buttonbox'` or `'gamepad'`.
- `RESPONSE_KEYS`: the keys buttons 1 to 4 send, in order: left middle, left index, right index, right middle.
- `ttl_key`: the key the scanner trigger arrives as (`'t'`, `'5'` and `'='` are already listed).
- `screen`: resolution, width of the visible image in cm, eye to screen distance in cm.
- `fullscr = True`, and `number` = the display the participant sees (0 main, 1 second).
- `center_shift`: only if the image looks off-center from the scanner bed; moves everything by [x, y] degrees.

## Equipment and connections

**Practice laptop**

- `constants.py`: `setup = 'keyboard'` (Xbox controller: `'gamepad'`). Keys: `RESPONSE_KEYS`.
- Buttons 1 to 4 are the keys D, F (left hand) and J, K (right hand) by default.
- Middle and index finger of each hand on the buttons: left on 1 and 2, right on 3 and 4.
  Answers use the index fingers: LEFT (2) and RIGHT (3). All four fingers stay on their
  buttons the whole time.

**Scanner computer**

- `constants.py`: `setup = 'buttonbox'` (or `'gamepad'`).
1. **Display:** projector or MR screen as a second, extended screen.
2. **Buttons:** one 4-button box or two 2-button boxes, through the interface (e.g. Current
   Designs 932) by USB. Left hand 1 and 2, right hand 3 and 4. Gamepad: 932 in joystick
   mode, index fingers on LT (LEFT) and RT (RIGHT).
3. **Trigger:** into the same interface. It arrives as the key t, 5 or =.

**Check before every session (recommended):** open a text editor → press buttons 1 to 4 →
4 keys appear in order → send one trigger → t, 5 or = appears. The 4 keys in
`RESPONSE_KEYS` should appear (d f j k on the keyboard). Gamepad: run `pad_test.py` instead.
Close the editor before starting the program.

## What each participant does

**The command** (one run each time, no dialog):

```
python run.py  sub-XX  set_a_practice|set_a  1-4  --run N  --no-ttl
```

| Part | Meaning |
|---|---|
| `python run.py` | always |
| `sub-XX` | participant code |
| `set_a_practice` or `set_a` | which set |
| `1` to `4` | block order (`set_a` only) |
| `--run N` | run number |
| `--no-ttl` | practice only: no trigger |

Docker (Linux): `bash run_docker.sh run.py ...` in place of `python run.py ...`.
Without `--run`, a dialog asks for the run number before each run instead (untick "wait for
TTL" there for practice).

**Practice.** Practice laptop, before the first scan session. About 45 to 60 min.

1. **Runs 1 to 9 (one task each):** `python run.py sub-XX set_a_practice --run 1 --no-ttl`,
   then `--run 2`, ... `--run 9`. Before each: read its task section, play the example.
   Below the recommended score: explain again, type the same command again.
2. **Run 10 (all tasks, 9.5 min):** `python run.py sub-XX set_a_practice --run 10 --no-ttl`.
   Then `--run 11` and `--run 12` if time allows.
3. **After:** copy `data/set_a_practice/sub-XX/` off the laptop.

**Scan sessions 1 and 2.** Scanner computer. Recommended: 4 runs per session (about 40 min of MTB); the
rest of the session can be used for other scans.

1. **Check:** text editor: buttons 1 to 4 give the right keys, one trigger gives t, 5 or =.
2. **Session 1, runs 1 to 4 (574 s each):** `python run.py sub-XX set_a 2 --run 1` (2 = the
   block order), then `--run 2`, `--run 3`, `--run 4`. Each waits for the scanner's first trigger.
   After each: check on the participant, press space to move on from the scoreboard screen.
3. **Session 2, runs 5 to 8:** the same command with the same block order, `--run 5` to `--run 8`.
4. **After each session:** copy `data/set_a/sub-XX/` off the computer. Fill in the lab notebook.

## During a run

1. **Open a terminal** in the `dbp_mtb` folder. Python: activate `.venv` first (see the README). Docker: nothing to activate.
2. **Type the command** (see [the command](#what-each-participant-does)). Docker: `bash run_docker.sh` in place of `python`. Participant code only, never their name.
3. **The run plays.** Scanner runs wait for the first trigger. Practice runs (`--no-ttl`) start at once.
4. **Score screen:** % correct per task. Press space: the program closes.

Next run: type the same command with the next `--run` number.

- **SPACE** leaves the score screen. Other keys do nothing there, so a stray press cannot skip it.
- **ESC** stops the run and quits. Use it if something goes wrong. The run is not complete: redo it.

!!! note "A run went wrong?"

    Note it in the lab notebook, then type the same command again (same participant code,
    block order and run number).

## Practice

**Before you start:** middle and index finger of each hand on the keys D F J K (index fingers
on F = LEFT and J = RIGHT), or index fingers on the Xbox controller's back triggers. Both
hands stay on the keys the whole time: practice for keeping still in the scanner.

**For each task (runs 1 to 9):**

1. **Read** the task's practice day instruction (in [Tasks](#tasks)) to the participant.
2. **Show:** play the example.
3. **Run:** if the task says so, `--run N --no-ttl`.
4. **Check:** score vs the task's recommended score.

Below the recommended score: explain again and type the same command again.

Feedback: tasks with an answer show a green check or red cross after each trial (nothing if
no button was pressed). Movie, knot and rest have no score: explaining is enough.

**Then: full practice runs.** Run 10 (all 18 blocks, 9.5 min), then runs 11 and 12 if time
allows: up to three runs that feel like the scanner runs.

### The 12 practice runs

Before the first scan session, on the practice laptop: `python run.py sub-XX set_a_practice --run N --no-ttl`

| Run | File | What is in it | Length | Do it? |
|---|---|---|---|---|
| 1 | run_01 | Reading: sentences, nonwords | 74 s | Optional |
| 2 | run_02 | Grid: easy, hard | 104 s | Yes |
| 3 | run_03 | Story: false belief, false photo | 74 s | Yes |
| 4 | run_04 | Search: hard (8 shapes) | 39 s | Yes |
| 5 | run_05 | Tower: stability, color | 78 s | Yes |
| 6 | run_06 | Rotation: hard | 69 s | Yes |
| 7 | run_07 | Numbers: hard (8 numbers) | 69 s | Yes |
| 8 | run_08 | Motor: left index, right index | 44 s | Yes |
| 9 | run_09 | Motor: feet, tongue | 44 s | Optional |
| 10 | run_10 | All 11 tasks, 18 blocks, like a scanner run | 574 s | Yes |
| 11 | run_11 | All 11 tasks, 18 blocks, another order | 574 s | If time allows |
| 12 | run_12 | All 11 tasks, 18 blocks, another order | 574 s | If time allows |

Runs 1 to 9 have one task each: read its task section and play the example first. Runs 10
to 12 have all 18 blocks, each in a different order, and feel like the scanner runs. The
files are in `run_files/set_a_practice/`.

### Practice menu (recommended)

Instead of typing each command, start the practice runs from a menu: `python tutorial.py`
(Docker: `bash run_docker.sh tutorial.py`).

![The practice menu: participant code, runs 1 to 12, finished runs ticked](assets/mtb/images/practice_menu.png){ width="300" }

- Type the participant code (sub-XX) once.
- Pick a run with the arrow keys and press Enter (or double-click). It runs with `--no-ttl`.
- The menu is locked while the run plays. When it ends, or is stopped with Esc, the menu
  comes back and finished runs get a ✓.
- Repeat a run: pick it again. Next run: pick the next one.
- Close the window when the practice is done.

## Tasks

### Reading

| Sentences | Nonwords |
|---|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/reading_sentences.mp4"></video> | <video controls preload="metadata" width="320" src="assets/mtb/videos/reading_nonwords.mp4"></video> |

**Practice day instruction:** Words will appear one at a time in the middle of the screen.
Sometimes they make a normal sentence, sometimes they are made-up words. Just read every word
silently. At the end you will see a picture of a hand pressing a button. Press RIGHT as soon
as you see it.

- **Practice:** Optional
- **Recommended score:** no score shown; make sure they are pressing when the image comes up
- **Conditions:** sentences, nonwords
- **Practice run file:** run_01

### Grid

| Easy | Hard |
|---|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/grid_easy.mp4"></video> | <video controls preload="metadata" width="320" src="assets/mtb/videos/grid_hard.mp4"></video> |

**Practice day instruction:** You will see a grid of boxes. Some boxes light up blue, a few
at a time, in four steps. Try to remember every box that lit up. Then two grids appear side
by side, and one of them shows exactly the boxes you saw. Press LEFT if it is the left grid,
RIGHT if it is the right one. You have 2 seconds to answer.

- **Practice:** Yes
- **Recommended score:** 75 % or more
- **Conditions:** easy (1 box per step), hard (2 boxes per step)
- **Practice run file:** run_02

### Story

| False belief | False photo |
|---|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/story_false_belief.mp4"></video> | <video controls preload="metadata" width="320" src="assets/mtb/videos/story_false_photo.mp4"></video> |

**Practice day instruction:** You will read a short story. After 10 seconds it is replaced by
a sentence about the story. Decide whether that sentence is true or false, given the story.
Press LEFT for true, RIGHT for false. You have 4 seconds to answer. Some stories are about
what a person thinks, others about things like photos, maps or signs.

- **Practice:** Yes
- **Recommended score:** 3 of the 4 stories correct
- **Conditions:** false belief, false photo
- **Practice run file:** run_03

### Search

| Example: hard (8 shapes) |
|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/search_hard.mp4"></video> |

**Practice day instruction:** You will see a set of shapes that look like corners. Look for
the upright letter L among them. Press LEFT if there is an L, RIGHT if there is none. Each
display stays up for only 2 seconds, so answer quickly.

- **Practice:** Yes
- **Recommended score:** 80 % or more
- **Conditions:** hard (8 shapes)
- **Practice run file:** run_04

### Tower

| Stability | Color |
|---|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/tower_stability.mp4"></video> | <video controls preload="metadata" width="320" src="assets/mtb/videos/tower_color.mp4"></video> |

**Practice day instruction:** You will watch short videos of a tower made of blocks, standing
on a floor that is half green and half red. The question comes after the video, and you have
2 seconds to answer. In the stability blocks, imagine the tower falling: would most of it
land on the green side or the red side? Press LEFT for green, RIGHT for red. In the color
blocks, ignore falling: does the tower have more blue or more yellow blocks? Press LEFT for
blue, RIGHT for yellow. After each answer you see a check if right, a cross if wrong.

- **Practice:** Yes
- **Recommended score:** 75 % or more (6 of the 8 videos)
- **Conditions:** stability, color
- **Practice run file:** run_05

### Rotation

| Example: hard |
|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/rotation_hard.mp4"></video> |

**Practice day instruction:** You will see two objects made of cubes. Decide whether they are
the same object, just turned around, or mirror images of each other. Press LEFT for same,
RIGHT for mirror. Take up to about 5 seconds, then answer even if you are not sure. This task
is hard, so do not worry if you miss some.

- **Practice:** Yes
- **Recommended score:** 60 % or more (50 % is chance)
- **Conditions:** hard (120 to 180 degrees)
- **Practice run file:** run_06

### Numbers

| Example: hard (8 numbers) |
|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/numbers_hard.mp4"></video> |

**Practice day instruction:** Number words will appear two at a time, in four steps. Remember
all eight numbers in order. Then two sequences of digits appear, one on the left and one on
the right. One matches what you saw; in the other, two neighboring numbers are swapped.
Press LEFT if the left one matches, RIGHT if the right one does. You have 3.5 seconds.

- **Practice:** Yes
- **Recommended score:** 70 % or more
- **Conditions:** hard (8 numbers)
- **Practice run file:** run_07

### Motor: left and right index

| Left index | Right index |
|---|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/motor_left_index.mp4"></video> | <video controls preload="metadata" width="320" src="assets/mtb/videos/motor_right_index.mp4"></video> |

**Practice day instruction:** The instruction screen says which finger: left index or right
index. Then a circle flashes quickly, 3 times a second. Press your button with that index
finger when the circle appears, and lift it when it disappears. Keep your other fingers, your
hands and your head still.

- **Practice:** Yes
- **Recommended score:** no score: taps with the circle, with that finger only, head still
- **Conditions:** left index, right index
- **Practice run file:** run_08

### Motor: feet and tongue

| Feet | Tongue |
|---|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/motor_feet.mp4"></video> | <video controls preload="metadata" width="320" src="assets/mtb/videos/motor_tongue.mp4"></video> |

**Practice day instruction:** The instruction screen names the body part: feet or tongue. The
circle is on for half a second, then off for half a second. Feet: pull the toes of both feet
up when it appears, point them away when it disappears. Tongue: mouth closed, touch your left
upper premolars when it appears, the right ones when it disappears. Keep your head completely
still.

- **Practice:** Optional
- **Recommended score:** no score: moves only the named body part, head still
- **Conditions:** feet, tongue
- **Practice run file:** run_09

### Movie

| Example |
|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/movie.mp4"></video> |

**Practice day instruction:** In the movie task you will watch a short movie clip with no
sound. There is nothing to press. Keep your head still and watch the screen.

- **Practice:** No (first seen in full practice run 10)
- **Conditions:** animated romance clips
- **Practice run file:** run_10 to run_12

### Knot

| Example |
|---|
| <video controls preload="metadata" width="320" src="assets/mtb/videos/knot.mp4"></video> |

**Practice day instruction:** In the knot task you will watch hands tie a knot with a rope,
try to remember the knot. There is nothing to press. Keep your head still.

- **Practice:** No (first seen in full practice run 10)
- **Conditions:** knot tying
- **Practice run file:** run_10 to run_12

### Rest

| Instruction screen | What they see (30 s) |
|---|---|
| ![Rest instruction screen](assets/mtb/images/rest_instruction.png){ width="320" } | ![Fixation cross](assets/mtb/images/rest_fixation.png){ width="320" } |

**Practice day instruction:** In the rest task you will only see a cross in the middle of the
screen. Look at it, relax and keep your head still. There is nothing to press.

- **Practice:** No (first seen in full practice run 10)
- **Conditions:** one (fixation cross)
- **Practice run file:** run_10 to run_12

## Scanning (two sessions)

Recommended: **session 1:** runs 1 to 4, **session 2:** runs 5 to 8, with the same block order.

**Remind the participant:** answers with the index fingers: LEFT and RIGHT. Head still in every block.

1. **Check:** they press buttons 1 to 4 while you watch the text editor. Scanner sequence: 574 s (574 / TR volumes).
2. **Start the run:** `python run.py sub-XX set_a <order> --run 1` (session 2: `--run 5`). Docker: `bash run_docker.sh run.py ...`. No `--no-ttl`.
3. **Start the scanner:** the terminal says "Waiting for first TTL": start the scanner. Its
   first trigger starts the run: 5 s cross, then the first instruction.
4. **After the run:** check on the participant, press space (the program closes), type the next `--run` number. Up to run 4 in session 1, run 8 in session 2.

!!! note "A run went wrong?"

    Note it in the lab notebook, then type the same command again (same participant code,
    block order and run number).

### Scan session checklist

**Before the participant arrives**

- [ ] `constants.py`: `setup = 'buttonbox'` or `'gamepad'`, `fullscr = True`, `number` = the participant's screen
- [ ] Text editor: buttons 1 to 4 give the 4 keys in order; one trigger gives t, 5 or =
- [ ] Block order: first session, choose it (1 to 4) and write it in the lab notebook; later sessions, the same one, from the notebook
- [ ] Runs for this session: 1 to 4 (session 1) or 5 to 8 (session 2)
- [ ] Scanner sequence set to 574 s (574 / TR volumes)

**Each run**

- [ ] Command: right participant code, block order and run number, no `--no-ttl`
- [ ] Terminal says "Waiting for first TTL", then start the scanner
- [ ] Run starts on the trigger (5 s cross, then the first instruction)
- [ ] After the run: check on the participant, press space, type the next run's command

**After the session**

- [ ] Copy `data/set_a/sub-XX/` to your lab's storage
- [ ] Lab notebook: date, code, block order, runs done, repeated runs, anything unusual

## After the session and troubleshooting

**After the session**

1. **Copy the data** to your lab's storage. Scanner computer: `data/set_a/sub-XX/`. Practice
   laptop: `data/set_a_practice/sub-XX/`. Includes `events/`, a BIDS events file for each scan.
2. **Fill in the lab notebook:** date, participant code, block order, runs done, repeated or
   stopped runs, anything unusual.

**Troubleshooting**

| Problem | What to do |
|---|---|
| Run never starts in the scanner | Wrong trigger key: check with the text editor, fix `ttl_key`. |
| Run starts before the scanner | The command had `--no-ttl`: press Esc, type it again without it. |
| Buttons do nothing or give wrong answers | Check `setup` and the order of `RESPONSE_KEYS`. Gamepad: 932 in joystick mode. |
| Wrong screen or wrong sizes | Check `number`, `size`, `width` and `distance` in `constants.py`. |
| Program stops with a usage message | Set name misspelled or block order missing (`set_a` needs 1 to 4). |
| Anything else | Note the exact error in the terminal and contact the MTB team (Bassel / Jorn / Anya). |
