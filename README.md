# Bloxoria

Bloxoria Classic Beta is an original, cross-platform social 3D game platform inspired by the clean, classic-era game-discovery experience.

## Project status
- Website: Coming Soon landing page.
- Browser engine: Three.js + Rapier prototype in `play.html`.
- App shell: installable PWA for supported browsers.
- Asset service: Node.js API scaffold in `server/`; it must be deployed separately before uploads or accounts work.

## Run locally
Open `index.html` through a local static server. For the 3D prototype, serve the repository over HTTP(S) and open `/play.html`.

## Asset API
`cd server && npm install && npm start`

The API stores uploaded assets locally in `server/uploads`. Configure `MAX_UPLOAD_MB` and `PORT`. Do not expose it publicly without HTTPS, authentication, rate limiting, malware scanning, and durable object storage.

## Technology
- Three.js / WebGL for browser 3D
- Rapier for physics
- PWA for installable app experience
- Node.js + Express for the separately hosted asset API

All branding, code, UI, and 3D assets in this repository are original Bloxoria work.