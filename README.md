# Bloxoria

Bloxoria Classic Beta is an original cross-platform social 3D game platform.

## Current repository contents
- `index.html`: Coming Soon landing page.
- `play.html`: optional browser-based 3D technology preview (not the native app).
- `game_client/`: Godot 4 native 3D client project. This is the real app/game client, not a browser wrapper.
- `server/`: Node.js HTTP + WebSocket game server and asset API.
- `manifest.webmanifest` and `sw.js`: installable PWA shell for the landing page.

## Publish the website (one-time GitHub setting)

The repository includes an automatic GitHub Pages deployment workflow. GitHub requires the repository owner to enable Pages once:

1. Open **Settings → Pages** in this repository.
2. Under **Build and deployment**, choose **GitHub Actions** as the source.
3. Save. Then open **Actions → Deploy Bloxoria Pages** and rerun the latest workflow (or push another commit).

After that, every push to `main` publishes the website automatically. The deployment workflow cannot enable the repository setting itself when its GitHub token lacks repository administration permission.

## Native game client
Open `game_client/` in Godot 4.3+. The current prototype has a real 3D scene, a block avatar, keyboard movement, jumping, a third-person camera, and multiplayer room synchronization. Set the server URL in `game_client/scripts/main.gd` to your deployed `wss://` endpoint.

## Multiplayer / asset server
```bash
cd server
npm install
npm start
```

- Health: `GET /health`
- List uploaded assets: `GET /api/assets`
- Upload: `POST /api/assets` with multipart field `file`
- WebSocket: `/ws?room=lobby&name=Player`

For a remote deployment, set `ALLOWED_ORIGINS` to your website origin(s), `PORT` and `MAX_UPLOAD_MB`. See `server/.env.example`.

**Important:** this is an early development server. Before public launch, add account authentication, per-user permissions, upload scanning, moderation, persistent database/object storage, abuse/rate controls, TLS (`https://` / `wss://`), and operational monitoring. Do not treat the prototype server as production-ready.

## Build targets
Godot can export native packages for Android, Windows, Linux, macOS and iOS. Android/desktop export needs matching Godot export templates. iOS packaging requires macOS, Xcode and Apple signing. No signed APK/EXE/IPA binaries have been generated yet.

All Bloxoria branding, code and original assets are independently created; Roblox proprietary code and assets are not included.
