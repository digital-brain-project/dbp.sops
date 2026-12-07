# After the session { #post-session }

Once the participant has left and the rooms are back in order
([Teardown](mri-teardown.md)), three things remain: stop the recordings, fill in the
tracker, and copy the data off the stimulus computer.

## Checklist { #checklist }

- [ ] Stop the OBS recording, if it is still running.
- [ ] Add the session's runs to the [recording tracker](session-log.md#recording-tracker).
- [ ] Copy the session's data from the stimulus computer to your site's storage (the table below).
- [ ] Compare the copy with the original (number of files, total size) before you delete
      anything from the stimulus computer.

## Where the data are on the stimulus computer { #where-the-data-are }

The scanner's images are not part of this: they follow your site's own route.

| Recorded by | Where |
|---|---|
| fmri-gym (games) | `<data_root>/sub-XX01/ses-NNN/beh/`, one folder per run |
| Multi-task battery | with `--rig`: `<data_root>/dbp_mtb/<set>/<participant>/`; without: `dbp_mtb/data/<set>/<participant>/` ([details](../mtb-instructions.md#after-the-session-and-troubleshooting)) |
| Cognitive tasks | with `--rig`: `<data_root>/dbp_cog_fmri/` ([details](../cognitive-tasks.md#how-to-run)) |
| Eye tracker | the `.edf` files, in the folder given to the eye-tracking programs with `--directory` (without it, the folder they were started in) |
| OBS | the screen recording, in OBS's recording folder |
| A session script made with the scheduler | the folders on its `DATA_DIR` and `SESSION_DIR` lines ([Session design](../session-design.md#session-level-information)) |

`data_root` is set in the [rig file](../acquisition-other.md#rig-file). When it is a
relative path, such as `data`, each toolbox takes it from the folder it was started in. An
absolute path puts the data of every toolbox in one folder.

## To be defined

- [ ] How each site's storage is organized: the untouched copy of a session, and the copy
      that is renamed and shared.
- [ ] The common file names of that shared copy
      (see [Naming conventions](../naming.md)).
- [ ] How the versions of the code that a session was acquired with are recorded.
