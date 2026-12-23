# AUTOGAME — Linux 3D Racing

A clean, native Linux 3D arcade racing game built with Godot 4. The project starts as a playable prototype with a procedural circuit, third-person chase camera, keyboard controls, lap timer, speed HUD and a reproducible Linux build workflow.

## Run from source

1. Install Godot 4.3 or newer.
2. Open `project.godot` in Godot and press **F6/F5** (or run `godot --path .`).

## Controls

- **W / Up:** accelerate
- **S / Down:** brake / reverse
- **A / Left**, **D / Right:** steer
- **Space:** handbrake
- **R:** reset car
- **Esc:** release mouse / pause focus

## Linux build

Use **Project → Export → Linux/X11** in Godot after installing the matching export templates, or run:

```bash
godot --headless --path . --export-release "Linux/X11" build/Autogame.x86_64
```

The GitHub Actions workflow builds a Linux x86_64 release artifact on pushes to `main` and publishes a downloadable archive when a version tag such as `v0.1.0` is pushed.

## Project structure

- `scenes/` — game and vehicle scenes
- `scripts/` — vehicle physics, track generation and HUD
- `.github/workflows/` — automated Linux build

This is the foundation for a larger racing game. Visual quality depends on the GPU and can be extended with licensed high-resolution car/track assets, PBR materials, lighting and post-processing.