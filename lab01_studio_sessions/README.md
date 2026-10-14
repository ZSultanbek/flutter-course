# Studio Sessions — Lab 1

A track is not made in one sitting. It is split into **sessions** —
songwriting, beatmaking, recording, mixing, mastering — and different
producers take different sessions. This app lists those sessions, shows who
has joined each one, and lets you join, leave, create, edit and reschedule
them. All data lives in memory.

| Lab part | In this app |
|---|---|
| item | `Session` — one session on a track |
| category | `Stage` (enhanced enum: label + icon), 5 values in production order |
| when | `startsAt` — past sessions can't be joined |
| limit / the list | `slots` / `producers` |
| mode | `remote` — the location becomes a link and must contain `://` |
| optional text | `brief` |
| favourite | star on every card |
| primary action | **Join** / **Leave** |

Seed data (`lib/data/seed.dart`) holds the five mandatory items: a
60-character title (`s01`), a full session (`s02`), a past session (`s03`),
a remote session (`s04`) and a session without a brief (`s05`).

## Screenshots

| Phone, light | Phone, dark | Tablet, grid |
|---|---|---|
| ![Phone light](screenshots/phone_light.png) | ![Phone dark](screenshots/phone_dark.png) | ![Tablet grid](screenshots/tablet_grid.png) |

## Decisions

The list of sessions and the profile live in the shell's `State`, because
it is the closest common parent of the three tabs and of every screen pushed
on top of them; the theme mode sits one level higher, in `MyApp`, because
`MaterialApp` itself needs it. The detail screen receives callbacks because
its changes (join, leave, edit, delete) must reach the shell's list while the
detail is still open, whereas the form produces exactly one result at the
moment it closes, so it simply returns the `Session` through `pop` — or
`null` when the user backs out. The grid is chosen by `LayoutBuilder`, not
`MediaQuery`, because it reacts to the width the list actually gets rather
than the size of the screen, so it would still be right inside a split view.
The form's `PopScope` compares every field's current value with the value the
form opened with, so typing a letter and deleting it again counts as clean.
With week 9's tools I would move the sessions and the profile into a
`ChangeNotifier` provided above `MaterialApp`, so the detail screen could
listen to it directly instead of keeping its own copy and passing callbacks
back up.

## Run

```sh
flutter run
flutter analyze   # No issues found!
flutter test
```
