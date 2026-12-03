# TPS Android

Android-focused adaptation of the Godot Engine Third Person Shooter Demo.

> This repository is currently a mobile-port scaffold. The upstream Godot project, scenes, models, textures, and audio must be imported before this can build as a complete game.

## Upstream

- Source: https://github.com/godotengine/tps-demo
- Godot 4.x project; see upstream README for version details and license.

## Android plan

1. Import the complete upstream project and preserve its license/attribution.
2. Add touch controls (left virtual joystick, right-side camera drag, aim/fire/jump buttons).
3. Add Android renderer and quality presets, then profile on physical devices.
4. Configure Android export and automate validation/builds with GitHub Actions.

## Current status

- [x] Create Android development repository.
- [ ] Import upstream project and assets.
- [ ] Integrate touch input with the existing player input synchronizer.
- [ ] Verify Godot editor import and Android export.
- [ ] Publish a tested APK.

No APK is available until the complete project is imported and built.