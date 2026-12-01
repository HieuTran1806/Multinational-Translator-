# Standalone deployment on Windows

Standalone mode runs the User web, Admin web, Spring Boot, PostgreSQL and media storage locally. Cloudflare Quick Tunnel publishes only the User web. No Neon, R2, Google Cloud, GitHub or Cloudflare account is required for this mode.

## First run (Windows x64)

1. Copy the repository (or clone it). Internet is required for first-time dependency downloads and for the public tunnel. Docker is not required.
2. Double-click `START-LOCAL.cmd`. Alternatively run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/local/start-local.ps1
   ```

3. The script checks Node.js, JDK, Caddy and cloudflared, installs missing tools through winget when available, downloads the pinned PostgreSQL 18.7 Windows x64 binary archive (SHA-256 checked), and builds missing application artifacts.
4. Windows may prompt for installation approval. If winget or a prerequisite is unavailable, install the named tool manually and rerun.
5. The output contains the current public User URL and the local Admin URL `http://127.0.0.1:5173`.

If a deployment is already running, stop it first with `STOP-ALL.cmd`. Cloud and Local modes share frontend/backend ports and are not intended to run simultaneously. Use START-CLOUD.cmd for Neon/R2, or START-LOCAL.cmd for PostgreSQL and local media. The shared common/start-all.ps1 defaults to Cloud if called directly.

## Local demo accounts

Flyway runs the existing dev migrations and demo seeds on an empty standalone database. The bundled example audio is a tone fixture, not narration.

- Admin: `admin01` / `123456` (existing dev seed, for local/demo only).
- Super Admin: `superadmin`, initial random password in `local-data/superadmin-password.txt`. This file contains the initial password only; a subsequent password reset does not update it.

The backend never loads the root cloud .env.local in Local mode. It uses PostgreSQL bound to 127.0.0.1:15432, local media and TTS provider none. Use the Admin UI to change demo passwords, upload audio/images and generate new visitor QR codes. QR links contain the current Quick Tunnel URL; a new tunnel requires new QR links.

## Data layout and moving to another Windows PC

```text
local-data/
  postgres/                 PostgreSQL 18 data cluster
  postgres-password.txt     Generated database credential
  superadmin-password.txt   Initial generated account password
  media/                    Uploaded/demo audio and images
  postgres.log              Database log
.cache/postgresql/          Downloaded PostgreSQL runtime (recreated if missing)
.cache/deployment/          Runtime process state and logs (do not copy)
```

For a fresh demo on another PC, copy the source only; omit local-data, .cache, node_modules, target, dist and private cloud env files. The first run creates a new local database and media.

To preserve local changes, first stop the full deployment via STOP-ALL.cmd. If PostgreSQL was started separately, also run scripts/local/stop-local-db.ps1. Copy the complete local-data folder to the root of the same project on the new Windows x64 machine. Preserve the database password file and media alongside the PostgreSQL cluster. Do not copy a running PostgreSQL data directory or copy deployment state. Use the same PostgreSQL major version and matching binaries; this setup pins 18.7. For moving across platforms or major versions, use a PostgreSQL logical dump/restore and copy media separately instead of copying the data directory. Protect the transferred folder; it contains credentials and actual database contents.

Local Mode does not copy production Neon data or R2 objects; a fresh database contains demo content only. Google Cloud TTS is disabled; OSM map tiles and the public tunnel still require Internet.

## Commands

```powershell
# Check/install prerequisites and build
powershell -ExecutionPolicy Bypass -File scripts/local/setup-local.ps1

# Start local database only (idempotent)
powershell -ExecutionPolicy Bypass -File scripts/local/start-local-db.ps1

# Start all locally (auto setup; builds if missing)
powershell -ExecutionPolicy Bypass -File scripts/local/start-local.ps1

# Rebuild before launching if source has changed
powershell -ExecutionPolicy Bypass -File scripts/local/start-local.ps1 -Rebuild

# Status and stop
powershell -ExecutionPolicy Bypass -File scripts/common/status.ps1
powershell -ExecutionPolicy Bypass -File scripts/common/stop-all.ps1

# Stop only the project PostgreSQL cluster (after stopping its backend)
powershell -ExecutionPolicy Bypass -File scripts/local/stop-local-db.ps1

# Existing cloud mode (requires original .env.local)
powershell -ExecutionPolicy Bypass -File scripts/cloud/start-cloud.ps1
```

The database is not deleted on stop. `local-data/` and `.cache/` are Git-ignored. Never publish either folder or a private environment file.
