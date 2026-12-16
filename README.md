# SoundCraft

A static music website — a hand-built front-end page (`index.html` + `style.css`) with audio tracks and artwork under `files/`. One of the early projects on this account (started December 2024).

## Tech

Plain HTML/CSS, audio assets in `files/` (`.wav`), served by nginx in Docker.

## Run anywhere with Docker

```bash
docker compose up --build
# then open http://localhost:8091  (set APP_PORT in the environment to change the host port)
```

## Run without Docker

Open `index.html` in a browser (or serve the folder with any static file server, e.g. `python3 -m http.server`).

