# Bloxoria native 3D client

This is the Godot 4 native-client project. It is not a browser wrapper: the game scene is rendered by Godot's 3D renderer and uses CharacterBody3D physics.

## Open
1. Install Godot 4.3 or newer.
2. Import this folder in Godot.
3. Run the project.
4. Start the Node.js game server from `../server`.
5. Set `server_url` in `scripts/main.gd` to your deployed server's secure WebSocket URL (`wss://...`) for remote play.

The initial client includes a procedural block avatar, a 3D test world, keyboard movement, jumping, a third-person camera, and WebSocket room synchronization.

## Export
Use Godot export templates to build Android, Windows, Linux, macOS and iOS packages. iOS export requires macOS and Apple's Xcode toolchain. This repository does not yet include signed store-ready binaries.
