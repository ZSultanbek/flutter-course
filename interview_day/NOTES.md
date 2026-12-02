# Practice 15 — Notes

Personal parts are marked **TODO (you)**. Only you can do them: your profile, people's answers, your recordings, your timings.

## Level 1 — ninety seconds on GitHub

### Repository audit (`flutter-course`)

- The Lab 2 equivalent is `ship_it/` (Backstage). Its README follows the starter order: what it is, screenshots, run lines including `USE_FAKES`, five-line architecture, test count, team.
- `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing. No key has ever been committed.
- No `build/` folder is tracked, but **`.idea/` is** (6 files at the repo root). It should be removed: `git rm -r --cached .idea`, then add `.idea/` to a root `.gitignore`.
- History: `where_things_go/` reads like a plan (one move per commit). The commits are spread over September and October, but **43 commits land on 2026-12-02**. A reviewer reads that day as "the final push". From here on, commit practice by practice as the work happens.
- The repository name `flutter-course` says what it is. Suggested description: *"Flutter course work: Backstage, a festival lineup REST client with offline cache, tests and a signed release."* Topics: `flutter`, `dart`, `provider`.
- Release: TODO (you). `gh auth login`, then:
  `gh release create v1.0.1 ship_it/releases/1.0.1+2/backstage-1.0.1+2-arm64-v8a.apk --title "Backstage 1.0.1 (2)" --notes "Try it on your phone: arm64 APK, signed, prod environment."`

### My profile in ninety seconds — TODO (you)

Open it in a private window with a timer.

- Saw: …
- Did not see: …

### A classmate's profile — TODO (you)

- Whose: …
- What I would ask them first (three sentences): …

## Level 2 — the CV

- A draft of the project paragraph and the skills split is in `CV_DRAFT.md`.
- Put the PDF in `docs/cv.pdf`, or a private link here: TODO (you)
- "What would you ask me first?" — TODO (you):
  - someone who hires developers: …
  - someone who does not: …

## Level 3 — recording

TODO (you): record yourself answering five questions, listen once, and write down two things to change.

- Questions recorded: …
- Change 1: …
- Change 2: …

## Level 4 — warm-ups

`warmups/` holds reference solutions to rehearse against: `warmup1_applause`, `warmup2_setlist`, `warmup3_track_form`. Each one analyzes clean and has one test.

The timed attempts are yours: an empty `flutter create`, a 20-minute timer, out loud. Commit when the timer stops, whatever state it is in.

| Warm-up | How far in 20 min | Where I stalled | What I'd say at minute 18 |
|---|---|---|---|
| 1. Applause counter, two screens | … | … | … |
| 2. Setlist: loading / error / empty / data | … | … | … |
| 3. Track form + validator test | … | … | … |

Warm-up 2, second attempt two days later:

- first attempt: __ min
- second attempt: __ min
- difference: __ min

## Level 5 — stories

All three are in `INTERVIEW.md`:

- the bug (versionCode 2002)
- the design decision (`ApiClient` takes `http.Client`)
- what I'd do differently (inject from day one)

TODO (you): tell one of them to the group, timed. Time: __ s.
