# Screens, response devices, etc. { #acquisition-other }

Everything a task needs to know about the room is written once, in a **rig file**. This
page says how to make it and check it, how to calibrate a gamepad, and which button each
task reads on each response device.

The commands below are run from the DBP_Welcome folder, on the stimulus computer. They
were checked against the toolbox versions that DBP_Welcome pins on 2026-12-08.

## The rig file { #rig-file }

A rig file is a JSON file that describes one acquisition setup: the participant's screen
(its size in pixels, and its measured width, height and distance from the eye), the
response devices, and how a run is started by the scanner.

- fmri-gym, the multi-task battery and the cognitive tasks all take it with `--rig`. They
  then use the same screen geometry, wait for the same trigger key, and save their data
  under the rig's `data_root`.
- The rig files are kept in DBP_Welcome, one per setup: `configs/<site>/rigs/<rig>.json`.
- A session script names its rig once, on its `RIG=` line
  ([Session design](session-design.md#session-level-information)). Check that line before
  an acquisition.

Make or change a rig file in fmri-gym's form, which checks every field. Run it on the
stimulus computer, with the real screen, response devices and trigger plugged in. The file
is made if it does not exist yet.

```bash
cd fmri_gym
uv run rig-setup --rig ../configs/<site>/rigs/<rig>.json
```

## Measuring the rig { #rig-measurement }

`rig-setup --measure` plays a few short tests on the rig and files their results: the
display, the frame timing, the trigger line, the response devices and the photodiode.

```bash
cd fmri_gym
uv run rig-setup --rig ../configs/<site>/rigs/<rig>.json --measure
uv run rig-setup --rig ../configs/<site>/rigs/<rig>.json --measure --long
```

- The **short** measurement (the first command) takes under a minute and is meant for the
  start of a session. Most of it is pressing the buttons that the screen asks for.
- The **long** one (with `--long`) takes about 25 minutes. It is done once per rig, and
  again after any change of hardware, driver or operating system.

The results are saved in the rig's `data_root`, under the subject `sub-rig`, and listed
in `rigmeasurements.tsv` in that folder.

## Gamepad calibration { #gamepad-calibration }

The calibration measures the sticks of the controller that is plugged in, so that a stick
is read correctly in the games.

```bash
cd fmri_gym
uv run gamepad-calibration --rig ../configs/<site>/rigs/<rig>.json
```

Each calibration is saved as a new file in `~/.config/fmri-gym/pads/`, on that computer.
A run reads the newest file of its controller. At Boston College the calibration is done
at every session, as part of the [scan room setup](collection/mri-setup.md#scan-room).

## Response buttons { #response-buttons }

The rig file says which devices are plugged in. Which button means what is set for each
run:

- **Multi-task battery and cognitive tasks**: by the controls file given with `--controls`,
  next to `--rig`. Each task has four response slots, 1 to 4, and the controls file says
  which button fills each slot.
- **Games**: by the curriculum file the run names. Its name carries the device and the
  layout, for example `rushhour/all-GMPD3-stick-nav.json`.

For the practice session, choose the controls files that put the answers on the same
buttons as in the scanner.

**Multi-task battery** (`dbp_mtb/controls/`). Answers use slots 2 and 3, called LEFT and
RIGHT in the [task instructions](mtb-instructions.md#the-18-task-blocks).

| Controls file | Device | Slot 1 | Slot 2 (LEFT) | Slot 3 (RIGHT) | Slot 4 |
|---|---|---|---|---|---|
| `mtb.json` | keyboard | ↑ | ↓ | ← | → |
| `mtb-triggers.json` | gamepad, back triggers | B | left trigger | right trigger | A |
| `mtb-GMPD3.json` | Current Designs gamepad, face buttons | X | A | B | Y |
| `mtb-HHSC-2x2.json` | button box | 1 | 2 | 3 | 4 |

**WCST and VCST** (`dbp_cog_fmri/controls/`). Slots 1 to 4 are the four cards, from left
to right.

| Controls file | Device | Slot 1 | Slot 2 | Slot 3 | Slot 4 |
|---|---|---|---|---|---|
| `wcst.json`, `vcst.json` | keyboard | 1 | 2 | 3 | 4 |
| `wcst_xbox.json`, `vcst_xbox.json` | Xbox controller | A | B | Y | X |
| `wcst-GMPD3.json`, `vcst-GMPD3.json` | Current Designs gamepad | A | B | Y | X |
| `wcst-HHSC-2x2.json`, `vcst-HHSC-2x2.json` | button box | 1 | 2 | 3 | 4 |

**ARC and syllogism** (`dbp_cog_fmri/controls/`; replace `arc` with `syllogism` in the
file names). Slot 1 accepts (ARC) or answers "valid" (syllogism), and slot 2 rejects or
answers "not valid". "Done reading" moves on from the examples or the premises.

| Controls file | Device | Slot 1 | Slot 2 | Done reading |
|---|---|---|---|---|
| `arc.json` | keyboard | 1 | 2 | 4 |
| `arc_xbox-LRYX.json` | Xbox controller | left trigger | right trigger | X |
| `arc_xbox-ABYX.json`, `arc_xbox.json` | Xbox controller | A | B | X |
| `arc-GMPD3-LRYX.json` | Current Designs gamepad | left trigger | right trigger | X |
| `arc-GMPD3-ABYX.json` | Current Designs gamepad | A | B | X |
