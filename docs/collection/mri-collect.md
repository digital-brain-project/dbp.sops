# Running tasks with MRI { #mri-collect }

!!! warning "Draft"
    This procedure is a draft and still needs review by each site.

This page describes how to run the task runs once the participant is in the scanner
and the [setup](mri-setup.md) is complete. It covers who does what between the
**researcher** (task computer) and the **MR staff** (scanner console), and what to do
when a run is interrupted and must be restarted.

## Flowchart

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400, "nodeSpacing": 30, "rankSpacing": 35}, "themeVariables": {"fontSize": "13px"}}}%%
flowchart TD
    classDef res fill:#e3f2fd,stroke:#1565c0,color:#0d47a1
    classDef mr fill:#fff3e0,stroke:#ef6c00,color:#e65100
    classDef part fill:#f3e5f5,stroke:#6a1b9a,color:#4a148c
    classDef decision fill:#fffde7,stroke:#f9a825,color:#000
    classDef stop fill:#ffebee,stroke:#c62828,color:#b71c1c

    start(["Setup complete, participant in scanner"]):::res
    comms["Intercom check: participant can hear and answer,
    knows the squeeze ball, button box tested"]:::res
    loc["MR staff: localizer and slice planning (check cerebellum
    and temporal pole coverage on a para-sagittal view)"]:::mr
    anat["MR staff: anatomical / fieldmap scans if planned for this session"]:::mr

    start --> comms --> loc --> anat --> nextrun

    nextrun["Researcher: pick the next run from the session plan and announce
    it to MR staff: task, run number, sequence name
    (e.g. func-bold_task-wcst_run-03)"]:::res
    nextrun --> prepconsole["MR staff: queue the sequence and check the series name
    matches exactly (ReproIn naming)"]:::mr
    prepconsole --> preptask["Researcher: start the task script for the same task and run,
    screen shows 'waiting for scanner trigger'"]:::res
    preptask --> instr["Researcher: brief instructions to participant over the intercom"]:::part
    instr --> ready{"Researcher ready,
    MR staff confirms?"}:::decision
    ready -- no --> preptask
    ready -- yes --> scan["MR staff: start the scan, the first trigger starts the task"]:::mr
    scan --> monitor["Researcher: monitor responses, eye tracking, physio, display, timing
    MR staff: monitor image quality and motion"]:::res

    monitor --> ok{"Run completed
    normally?"}:::decision
    ok -- yes --> logok["Researcher: log run as complete in the session log
    (time, series number, notes)"]:::res
    logok --> checkin["Researcher: check in with participant
    (comfort, alertness, short break if needed)"]:::part
    checkin --> more{"More runs and
    scanner time left?"}:::decision
    more -- yes --> nextrun
    more -- no --> finish(["Go to teardown"]):::res

    ok -- "no: squeeze ball, task crash, missed trigger,
    display or response problem, excessive motion" --> stopscan["MR staff: stop the scan
    Researcher: stop the task script"]:::stop
    stopscan --> lograbort["Researcher: log the interruption: run, series number, time, reason"]:::res
    lograbort --> talk["Talk to participant over intercom: are they OK and willing to continue?"]:::part
    talk --> safe{"Participant OK and
    cause fixable now?"}:::decision
    safe -- no --> endsess(["End the session early: remove participant,
    go to teardown, reschedule the remaining runs"]):::stop
    safe -- yes --> fix["Fix the cause: restart the task software,
    check trigger or response box, re-brief participant"]:::res
    fix --> retries{"Restart limit reached?
    (site limit, TBD)"}:::decision
    retries -- yes --> skip["Skip this run for today, log it,
    and add it to a later session"]:::res
    skip --> more
    retries -- no --> copyseq["MR staff: copy the interrupted sequence, keep the same
    name and run index; do NOT rename it or increase the run number"]:::mr
    copyseq --> restarttask["Researcher: relaunch the same task and run from the beginning"]:::res
    restarttask --> ready
```

**Legend:** blue = researcher, orange = MR staff, purple = interaction with the participant,
yellow = decision, red = stop.

## Repeating an interrupted run (ReproIn)

Scanner series names follow the [ReproIn](https://github.com/ReproNim/reproin) convention
(for example `func-bold_task-task_run-02_acq-MB4p1`, see [MRI sequence](../acquisition-mri.md)),
so the data can be converted to BIDS automatically with HeuDiConv. Following the
ReproIn rule for cancelled runs:

- **Copy the interrupted sequence at the console and run it again with exactly the same
  name, including the same `_run-<NN>`.** Do not rename it or move to the next run number.
- At conversion, when several series have the same name, **only the last one is kept**
  as the BIDS run; the earlier ones get a `__dup0<N>` suffix and are set aside.
- So the last acquisition under a given name must be the good one. If a later run
  under the same name is also interrupted, copy it again.
- Do not use `+`, `_` or `-` inside task, acquisition, or run labels, so cancelled
  runs can be detected.
- Always write the interrupted series number and the reason in the session log so the
  `__dup` series can be checked during [QA/QC](../qa-qc.md).

The task software must also restart the **same run** (same run number, same stimulus
list) so that the behavioral log files match the kept BIDS run.

## Scans and breaks at Boston College { #bc-scans-and-breaks }

!!! info "Source and status"
    This section is the Boston College team's own checklist for the scanning part of a
    session. The other sites have not reviewed it yet.

**Order of the scans**

1. Head scout.
2. Anatomical scan (about 5 minutes).
3. The functional runs. Before each one, talk to the participant, remind them of the task
   or the game, and confirm that the task is armed and waiting for the trigger.

Two task programs wait for the experimenter before they wait for the scanner's trigger
(multi-task battery 1.4.7 and the cognitive tasks, as pinned by DBP_Welcome on 2026-12-08):

- **Multi-task battery**: press Enter on the stimulus computer, then start the scan.
- **Cognitive tasks**: press Space. The participant then sees the task's instructions, and
  the task waits for the trigger after them.

During the runs, monitor the participant's comfort and motion, and check in with them
between runs. Keep the scan log as you go: run numbers, repeats, tasks and games, breaks,
and anything unusual ([Session log](session-log.md)).

**When the participant comes out for a break**

When they return:

- [ ] Repeat the metal checks: ferromagnetic detection outside the control room, then the
      metal detector wand in the control room. Check yourself for loose metal before you
      go back into the scan room.
- [ ] Position the participant again, as in [setup, step 4](mri-setup.md#participant-in-scanner):
      earphones or earplugs, foam pads, tape on the forehead, head coil, controller taped
      to the table, squeeze ball, elbow pads, laser alignment, mirror, isocenter.
- [ ] Check the camera image on the eye tracker's computer. Adjust the focus and the image
      quality if needed.
- [ ] Intercom check from the control room.
- [ ] Before any task or game: run the head scout again, then the TopUp scans.
- [ ] Start the task or the game.
- [ ] Write the break in the scan log.

## To be defined

- [ ] Boston College: the names and the order of the TopUp scans run after a break, and
      whether they are also run at the start of the session.
- [ ] Boston College: when the eye-tracker calibration is done, relative to the head scout
      and the anatomical scan.
- [ ] Maximum number of restarts of a run per session at each site.
- [ ] Whether a task can resume mid-run or must always restart from the beginning
      (see each task in [Common cognitive tasks](../cognitive-tasks.md)).
- [ ] Naming of the behavioral log files for restarted runs (keep all attempts).
- [ ] Where each site stores its [session log](session-log.md), and how a stopped or
      repeated run is entered in it.
