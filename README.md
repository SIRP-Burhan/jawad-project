# Authentic Vintage Warehouse

Internal warehouse management app for vintage clothing bundles. Runs entirely
on a single Windows host with no internet required after the first install.

- **Frontend** — Next.js 14 + TypeScript + Tailwind, served by `next start`
- **Backend** — FastAPI + SQLite, with chunked resumable uploads (uses
  `ffmpeg` on the host for video transcoding)

---

## Quick start (Windows)

### Prerequisites

Install these once on the host. All three are free and have offline
installers.

| Tool | Version | Where |
|---|---|---|
| Python | **3.12** (64-bit) | https://www.python.org/downloads/windows/ |
| Node.js | **20 LTS** | https://nodejs.org/en/download |
| ffmpeg | any recent build | https://www.gyan.dev/ffmpeg/builds/ |

When installing Python, **tick "Add python.exe to PATH"**. For ffmpeg, unzip
the build and add its `bin` folder to the system PATH (Settings →
Environment Variables → Path → New).

Verify in a fresh `cmd.exe` window:

```
python --version
node --version
npm --version
ffmpeg -version
```

### One-time setup (with internet)

From the project folder, double-click **[install.bat](install.bat)** (or run
it from a terminal). It will:

1. Create a Python virtual environment in `.venv\`
2. Install all backend Python dependencies from
   [backend/requirements.txt](backend/requirements.txt)
3. Run `npm ci` in [frontend/](frontend/) to install Node packages
4. Run `npm run build` to produce the production Next.js bundle

After this finishes the host can be taken fully offline — every package is
already on disk.

### Launching the app

Double-click **[start.bat](start.bat)**. Two terminal windows will open:

- **AVW Backend** — FastAPI + uvicorn on `http://127.0.0.1:8080`
- **AVW Frontend** — Next.js on `http://127.0.0.1:3000`

Then open the app in your browser:

```
http://localhost:3000
```

To use it from another device on the same LAN, replace `localhost` with the
host's IP, e.g. `http://192.168.1.50:3000`. (See *LAN access* below if the
firewall blocks the connection.)

To stop the app, close both terminal windows.

### Default admin

The very first user that registers becomes Admin and is auto-approved.

---

## Where the data lives

Everything stateful sits next to the project folder, so backups are just a
matter of copying these directories:

| Path | Contains |
|---|---|
| `backend\data\warehouse.db` | SQLite database (users, bundles, items) |
| `backend\uploads\` | every uploaded image and video |

To back the whole thing up, zip both folders while the backend is stopped.

---

## Editing the clipboard template

The format used by the **Copy** button on bundles lives in a single JSON file:

```
backend\app\templates\clipboard.json
```

Edit it in any text editor and restart the backend window for the changes to
take effect. Available tokens:

- **Header / footer**: `{bundle_code}`, `{bundle_name}`, `{status}`,
  `{created_at}`, `{item_count}`, `{image_count}`
- **Item**: `{n}`, `{gender}`, `{brand}`, `{article}`, `{number_of_pieces}`,
  `{gift_pcs}`, `{grade}`, `{size_variation}`, `{comments}`

---

## Roles

| Role | Can | Cannot |
|---|---|---|
| Admin | Everything (create / edit / delete bundles, approve users, change roles) | — |
| Content Creators | Create new bundles, edit existing bundles (items + media), copy details | Delete a whole bundle, manage users |
| Listing Executives | View bundles, download media, copy details | Create or modify bundles |

The very first user who registers becomes Admin and is auto-approved.
Subsequent users land in **pending** until an admin approves them.

### Password reset

Users can self-reset their password from the **Forgot password?** link on
the login page. After a reset they go back to **pending** and have to be
re-approved by an admin in person — that's the security model.

The **admin** account's password is locked at the backend and can never be
reset (`/users/reset-password` returns 403 for any user with role `Admin`).

---

## Troubleshooting

### Port 3000 or 8080 is taken

Edit [start.bat](start.bat) and change the port numbers:

- Backend port: change `--port 8080` (and update `BACKEND_URL` to match)
- Frontend port: append `-- -p 3001` to the `npm run start` command

### LAN access — other devices can't reach the app

Windows Firewall blocks inbound connections to Node and Python by default.
The first time you run `start.bat`, Windows should pop up a prompt asking
whether to allow Node.js and Python on **Private networks** — tick the box
and click **Allow access**.

If you missed the prompt, open *Windows Defender Firewall → Allow an app or
feature* and tick **Private** for Node.js and Python.

### Big videos won't upload

Uploads are chunked at 10 MB per request. If your videos are huge:

1. Check the *AVW Backend* window for errors — most likely cause is missing
   ffmpeg, so double-check `ffmpeg -version` works in a new terminal.
2. Look at the uvicorn timeout flags in [start.bat](start.bat) — they are
   already generous (75s keep-alive, 600s read).

### "Admin password cannot be reset"

That's by design. Re-read the **Roles → Password reset** section.

### Stack won't start after reboot

There's no auto-start. Either double-click [start.bat](start.bat) after
logging in, or drop a shortcut to it into
`shell:startup` (paste that into the Run dialog) so it launches with
Windows.

### `install.bat` fails on `npm ci`

Almost always a missing or wrong-version Node. Make sure `node --version`
prints **v20.x** in a fresh terminal — if it prints something older, fix
your PATH so the Node 20 install comes first.

---

## Architecture at a glance

```
                ┌────────────────────────────┐
                │       Browser (LAN)        │
                └─────────────┬──────────────┘
                              │ http://host:3000
                              ▼
                ┌────────────────────────────┐
                │    Next.js standalone      │
                │      (npm run start)       │
                │   rewrites /api/* ─────────┼────┐
                └────────────────────────────┘    │
                                                  │ http://127.0.0.1:8080
                                                  ▼
                                       ┌────────────────────┐
                                       │  FastAPI + uvicorn │
                                       └─────────┬──────────┘
                                                 │
                                  ┌──────────────┴──────────────┐
                                  ▼                             ▼
                        ┌──────────────────┐         ┌──────────────────┐
                        │ backend\data\    │         │ backend\uploads\ │
                        │   warehouse.db   │         │   (media files)  │
                        └──────────────────┘         └──────────────────┘
```

- The Next.js dev server proxies every `/api/*` request to FastAPI on
  `127.0.0.1:8080`, so the frontend can keep using the relative `/api`
  base URL it ships with by default and there are no CORS issues.
- Video compression happens **on the client device** in the browser before
  the file is uploaded — the server stores bytes and uses ffmpeg only when
  it needs to remux or generate thumbnails.
