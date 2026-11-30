# NEON RUSH 3D — Swift 5 / SceneKit

A starter iOS arcade project featuring a procedural 3D neon flight scene.

## Included
- `NeonRush3D.xcodeproj` — Xcode project
- `Sources/AppDelegate.swift` — iOS app entry point (no SceneDelegate, so iOS 12 works)
- `Sources/GameViewController.swift` — SceneKit view, touch input and HUD wiring
- `Sources/GameScene.swift` — 3D scene, procedural ship, obstacles, crystals, camera, lighting, gameplay loop
- `Sources/HUDView.swift` — UIKit menu/HUD, pause, restart and profile button
- `Sources/ProfileStore.swift` — local profile, best score and progression persistence
- `Sources/InterfacePreferences.swift` — in-app legacy/modern and keyboard appearance preferences
- `Resources/Info.plist` — app metadata, iOS compatibility setting
- `.github/workflows/build-unsigned-ipa.yml` — GitHub Actions build workflow

## Requirements
- Swift language version: 5.0
- iOS deployment target: 12.0
- SceneKit + UIKit
- iPhone/iPad (arm64)
- No third-party dependencies

## Open and run
1. Unzip the archive.
2. Open `NeonRush3D.xcodeproj` in Xcode on a Mac.
3. Select the `NeonRush3D` target.
4. Set a unique Bundle Identifier in Build Settings.
5. Choose an iPhone simulator and press Run.
6. For a real device, configure Signing & Capabilities with a valid Apple development team/profile.

## GitHub Actions
1. Create a repository and upload the contents of this folder.
2. Open Actions and run `Build unsigned IPA`.
3. Download the `NeonRush3D-unsigned-ipa` artifact.
4. The artifact is unsigned; it must be signed with a valid profile before normal installation on an iPhone.

## Compatibility note
The app uses UIKit + SceneKit APIs available on iOS 12. The `UIDesignRequiresCompatibility` key is included in Info.plist as requested; OS-level handling of that key depends on the iOS version. The in-app interface and keyboard appearance preferences are separate app settings. An app cannot globally replace the system keyboard.

## Current prototype scope
This is a playable 3D foundation, not the final large-scale tournament/simulator release. The ship and obstacles are procedural SceneKit geometry; external art/audio assets, online tournaments and multiplayer are not included yet. System sound effects are used for pickups/collisions.
