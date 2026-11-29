# rdp-old

An early experiment that turns a **GitHub Actions `windows-latest` runner** into a
remotely reachable Windows desktop using **Avica Lite** for remote access.

It is superseded by [Remote-desktop-control](https://github.com/matrixlolz/Remote-desktop-control)
(AnyDesk-based). This repo is kept for reference.

<p align="left">
  <img src="matrix.jpg" width="520" alt="Wallpaper used by wall.bat" />
</p>

---

> ### ⚠️ Read before using
>
> This uses GitHub Actions runners — which GitHub provides for CI/CD — as general
> purpose remote desktops. That is against the GitHub Terms of Service and can get
> the account or organisation suspended, and it will burn through your included
> Actions minutes. It also sets a known, weak password on a machine that is
> exposed to the internet through a third-party remote-access tool.
>
> Treat it as a learning artifact, not something to run on an account you care
> about.

---

## How it works

```
GitHub Actions (windows-latest)
  └── Downloads.bat
        ├── pulls setup.py / show.bat / loop.bat / wall.bat from this repo
        ├── downloads AvicaLite, Telegram, WinRAR, VM-QuickConfig
        ├── pip installs requests, pyautogui
        ├── silently installs Telegram + WinRAR
        ├── net user runneradmin TheMatr1x
        ├── starts AvicaLite and runs setup.py
        └── runs wall.bat (sets the wallpaper)
  └── show.bat   → prints the connection info
  └── loop.bat   → runs loop.py to keep the job alive
```

### `setup.py`

Waits for AvicaLite to load, then clicks a **hardcoded list of screen
coordinates** to accept incoming remote access:

```python
actions = [
    (960, 540, 3),  # focus centre
    (900, 650, 3),  # main area / get started
    ...
    (249, 203, 4),  # allow remote access (x4)
    (447, 286, 4),
]
```

Then it screenshots the desktop, uploads the PNG to GoFile, and **rewrites
`show.bat` in place** so the generated file contains the GoFile link alongside
the fixed username/password:

```bat
echo User name : runneradmin
echo User Pass : TheMatr1x
echo Avica Remote ID Link:
echo https://gofile.io/d/...
```

Because the clicks are pixel coordinates, this only works at the runner's
default resolution and only while the AvicaLite UI looks exactly as it did when
the coordinates were recorded.

### `loop.py`

A blocking keep-alive loop. Every 10 seconds it:

- kills any process whose name is in `included_processes` (currently just `CTFarm.exe`),
- appends the names of processes using more than 50 % CPU to `<hostname>.txt`,
- sleeps.

It does **not** kill arbitrary high-CPU processes — only the names you list.

### `wall.bat`

Downloads `matrix.jpg` from this repo, copies it into the Windows theme cache and
refreshes the desktop via `RUNDLL32 USER32.DLL,UpdatePerUserSystemParameters`.

---

## Usage

### 1. The workflow is not active as committed

The workflow lives at `yml/matrix.yml`, **not** in `.github/workflows/`, so GitHub
does not run it. In your own fork, move it into place:

```bash
mkdir -p .github/workflows
git mv yml/matrix.yml .github/workflows/matrix.yml
git commit -m "enable workflow"
git push
```

### 2. Trigger it

GitHub → **Actions** → **Matrix-RDP** → **Run workflow**.

### 3. Get the credentials

The job runs `show.bat` in the **Show Website** step. It prints:

| | |
|---|---|
| Username | `runneradmin` |
| Password | `TheMatr1x` (set by `net user runneradmin TheMatr1x` in `Downloads.bat`) |
| Remote ID | the GoFile link that `setup.py` uploaded |

Open the GoFile link to read the Avica ID from the screenshot, then connect with
the Avica client.

---

## Project structure

```
rdp-old/
├── yml/
│   └── matrix.yml        # the workflow (inactive until moved to .github/workflows/)
├── Downloads.bat         # downloads + installs everything, then launches setup.py
├── setup.py              # PyAutoGUI clicks through AvicaLite, uploads screenshot
├── show.bat              # prints username / password / GoFile link
├── loop.bat              # installs psutil, fetches and runs loop.py
├── loop.py               # keep-alive + CPU logger
├── wall.bat              # sets matrix.jpg as the desktop wallpaper
├── matrix.jpg            # the wallpaper
└── README.md
```

---

## Requirements

- A GitHub account with Actions enabled (the job requests `timeout-minutes: 200`)
- Nothing local except an Avica client to connect with
- Python and PyAutoGUI are installed by `Downloads.bat` on the runner

---

## Notes & limitations

- **Fixed pixel coordinates.** Any change to the AvicaLite installer UI, Windows
  scaling or runner resolution breaks `setup.py` silently — it keeps clicking
  into empty space and still produces a screenshot.
- **`timeout-minutes: 200`** is under GitHub's 6-hour cap, so the job dies on its
  own; `loop.py` does not extend that.
- **Credentials are static and public.** `runneradmin` / `TheMatr1x` is written in
  the bat file in this repo. Anyone who finds the Avica ID can log in.
- **The wallpaper step is best-effort.** `wall.bat` copies into the theme cache
  and nudges Windows to reload it; it does not survive a fresh runner.
- **Dead URLs were repaired.** Every `raw.githubusercontent.com/matrixlolz/rdp/...`
  reference pointed at a repo that no longer exists (this one was renamed to
  `rdp-old`), so the workflow could never have completed. The links now point at
  `matrixlolz/rdp-old`.
- **`wall.bat` had an undefined variable.** It copied `%CachedImage%`, which was
  never set, so the cached wallpaper was never written.

---

## License

No licence file is included in this repository. The original README displayed an
MIT badge, but there is no `LICENSE` file, so no licence terms are actually
granted. Ask the author before reusing the code.

---

## See also

- [Remote-desktop-control](https://github.com/matrixlolz/Remote-desktop-control) — the maintained AnyDesk-based version of this idea
