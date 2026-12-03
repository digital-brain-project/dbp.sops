# Naming conventions { #naming }

!!! warning "Placeholder — conventions not decided yet"

    This page will define the project's standard naming conventions. The choices
    below still need to be made and agreed; **nothing here is final and the
    actual conventions are intentionally not filled in yet.** Until they are,
    runs are tracked in the lab notebook (see the
    [multi-task battery](mtb-instructions.md) SOP).

## Decisions to make

- [ ] **Subject IDs** — canonical format (e.g. `sub-W01`?), who assigns them,
      and how the pseudonym ↔ enrollment mapping is held (kept off the shared
      store; see de-identification in the data formats SOP).
- [ ] **Sessions** — `ses-<label>` scheme (sequential numbering vs. a
      date-shifted label).
- [ ] **Tasks / paradigms** — canonical `task-<label>` strings for each paradigm
      (battery, cognitive tasks, games, retinotopy), shared with the event
      `task` vocabulary.
- [ ] **Scans / sequences** — BIDS entity naming for acquired data
      (cf. `func-bold_task-…_run-…_acq-…` in the MRI acquisition SOP).
- [ ] **Run numbering** — zero-padding, when the counter resets (per session vs.
      per subject), and ordering across modalities.
- [ ] **Aborted / repeated / "bad" runs** — how to name and flag a run that went
      bad so it is **kept but clearly marked**, rather than overwritten or
      silently renumbered (the pilot currently shows ambiguous redos such as
      `…_run-001` alongside `…_run-001_02`).
- [ ] **Multi-part / continued runs** — convention for a single run split across
      files.
- [ ] **Directory layout** — where behavioural, imaging and `events/` files sit
      relative to the BIDS tree.

<!-- TODO (owner: Basile): do not fill in the actual conventions until agreed. -->
