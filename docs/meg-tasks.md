MEG tasks
=========

Several tasks, most of them ported from the fMRI localizers and cognitive tasks, are implemented in the DBP_MEG repository.

As of the 2026-12-17, the following programs are available: 

| Program                    | Typical duration                         | Max           |
| -------------------------- | ---------------------------------------- | ------------- |
| MEG-retinotopy             | 2.2 min                                  | 2.2 min       |
| MEG-left-right             | 3.0 min                                  | 3.0 min       |
| MEG-button-press           | 2.0 min                                  | 2.0 min       |
| MEG-spatial-working-memory | 5.9–6.5 min (RT 0.5–1.5 s)               | 6.9 min       |
| MEG-visual-search          | ≈4.7 min (RT ≈1 s)                       | 8.0 min       |
| MEG-verbal-working-memory  | 5.5–6.2 min (RT 0.5–1.5 s)               | 7.5 min       |
| MEG-theory-of-mind         | 8–9 min                                  | 9.2 min       |
| MEG-movie                  | 4.0 min                                  | 4.0 min       |
| MEG-Intuitive-Physics      | 8.2 min                                  | 8.4 min       |
| MEG-Mental-Rotation        | ≈5.4 min (RT 2–3 s)                      | 9.6 min       |
| MEG-ARC                    | ≈7–9 min                                 | 11.7–11.9 min |
| MEG-VCS                    | 7.2 min                                  | 7.2 min       |
| MEG-WCS                    | 7.2 min                                  | 7.2 min       |
| MEG-Syllogism              | ≈6.1–7.8 min (reading 10–15 s, RT 2–3 s) | 10.9–11.1 min |
| MEG-freeviewing            | 7.8 min                                  | 7.8 min       |
| MEG-eye-movements          | 2.5 min                                  | 2.5 min       |
| MEG-Reading-Sentences      | 8.4 min per run                          | 8.7 min       |

The code and the documentation are at https://github.com/digital-brain-project/DBP_MEG

This is a private GitHub repository; to clone it, you need to be a member of the digital-brain-project organization.

## Installation

To install the programs:

1. Install [Git](https://git-scm.com/install/) if it is not already installed.

2. Install the [Go software development kit](https://go.dev/dl). 

   In case you install Go manually, say, in `/home/xyz/go-sdk/go` make sure that `/home/xyz/go-sdk/go/bin` is added to your PATH environment variable so that when you type `go version` on a command line, it is recognized as a command and prints a version number. 

3. Clone the repository, build the executables and download extra stimuli.

```
git clone https://github.com/digital-brain-project/DBP_MEG.git
cd DBP_MEG
./build.sh          # if you are under Windows: build.bat 
```

`build.sh` reads the source code from `cmd/` and builds the programs inside `bin/`.
It also installs `session-menu` (from <https://github.com/chrplr/session-menu>)
in `bin/`.

Some programs require assets (stimuli) that are not included in the repository because they are too large. To get them, run, once and for all:

```
./get-stimuli.sh
```

In the future, when you want to upgrade the programs to their latest versions:

```
cd DBP_MEG
git pull
./build.sh
```

More detailed installation instructions are provided in the `QUICKSTART.md` and `README.md` files at the root of the DBP_MEG project.

On a Linux PC that sends triggers (e.g. the MEG stimulation PC), also follow `LINUX_SETUP.md`, once: it sets up the permissions, real-time priority, the parallel port, the response box and the CPU clock.

## Running the programs

After the build step, the programs are all in `DBP_MEG/bin`. You can launch any of them by just clicking on their icons from the File Explorer (the Finder under macOS). This will first open a dialog box that lets you enter a subject identifier. You can just skip it and press the `Return` key to start.

**The 'go' screen.** Every MEG program first displays "Waiting for 'g' press..." and only shows its instructions when the operator presses `g` on the stimulus PC's keyboard (a key that the participant's response buttons never send, so the participant cannot skip this screen). The key can be changed with the `-go-key KEY` command-line option, or for every run on a PC with `go-key = "KEY"` in `site.toml`. `-go-screen=false` (or `go-screen = false` in `site.toml`) skips this screen altogether.

This is only for testing purposes, as for real acquisitions, the programs will need to read parameters from the command line, for example to indicate which controller to use, which trigger device and its configuration (e.g. parallel port).

All programs, when executed from the command-line with a `-h` flag, provide a long list of parameters (try, e.g., `bin/MEG-left-right -h`). Most options will be set once and for all in a `site.toml` file at the root of the project (see the [Configuration](#configuration) section below).

To execute actual acquisition sessions, it is highly recommended to use the `bin/session-menu` program: it will read session scripts (created manually or with the Scheduler) that describe the sequences of tasks and let you launch them with some flexibility.

## Where the data go

Each run writes two files, `<program>_sub-<subject>_date-<YYYYMMDD>-<HHMMSS>.csv` (the data) and `...-info.txt` (the settings, the program version and timing checks). By default, they are saved in the `goxpy_data` folder in the user's home directory (`~/goxpy_data` on Linux and macOS, `%USERPROFILE%\goxpy_data` on Windows). The folder is chosen in this order:

1. the `-results-dir DIR` command-line option (also usable on a line of a session file);
2. the `GOXPY_DATA` environment variable, if set (e.g. `GOXPY_DATA=/data/DBP_MEG bin/session-menu`);
3. `results-dir` in `site.toml` (`rig2toml` and `-rig` set it to `<data_root>/dbp_meg` from the rig file's `data_root`);
4. otherwise, `~/goxpy_data`.

The `README.md` of each program, in `cmd/<program>/`, describes the columns of its data file.

## Configuration

The descriptions of the PC, the controller(s) and the mappings from keys to actions for the different games are handled by the configuration files `site*.toml` and `controls/*.json`.

If you have already created a rig file with the rig setup of fmri-gym, you can use the `rig2toml` command to convert it to `site.toml`. The programs also accept a `-rig FILE` option that directly reads the json file created by rig setup. 

The configuration process is detailed in `DBP_MEG/README.md`. Unfortunately, the configuration system has become quite complicated because it is the result of merging 3 different configuration systems (fmri-gym `configs/*.json` files, `DBP_MEG/site.toml` file, and the Scheduler `controls/*.json`).

A file `site.f310.toml` provides an example of a configuration for a xbox-like gamepad. Plug in your xbox gamepad and try:


```
bin/MEG-ARC -config site.f310.toml
```

TODO: provide more guidance about the configuration process: 1. PC setup / 2. controller setup / 3. games setup.
