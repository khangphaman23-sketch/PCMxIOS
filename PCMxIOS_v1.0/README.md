# PCMxIOS v1.0 (Mobile)

Starter source for an iOS 16 jailbreak project:
- `Tweak/`: Theos/Logos tweak with an in-app floating menu UI.
- `App/`: separate iOS settings-app source skeleton.
- The tweak currently demonstrates UI only. It does **not** inject touch events, synthesize game controls, or bypass game protections.

## Requirements
- macOS or Linux build environment with Theos installed
- iOS SDK supported by your Theos setup
- A jailbroken test device for runtime testing

## Important
1. Edit `Tweak/PCMxIOS.plist` and replace `com.example.targetapp` with the bundle identifier of an app you own/use for testing.
2. The tweak is intentionally limited to the configured target bundle. Do not inject it into every app.
3. Build/install the tweak from `Tweak/` with `make package`.
4. `App/` is a separate app source skeleton. It needs to be built/signed as an IPA separately; this repository does not contain signing certificates or provisioning profiles.
5. The app and tweak settings bridge is not wired yet. The first version provides the visual foundation only.

## Tweak build
```sh
cd Tweak
make package
```

## App build
Open `App/PCMxIOS.xcodeproj` in Xcode on macOS, select a valid signing team, then Archive/export an IPA.
The project file is a minimal starter and may need SDK/build-setting adjustments for your Xcode version.

## RootHide note
RootHide/Dopamine package installation and injection behavior varies by setup. Verify the package layout and install method against the Theos/rootless setup you use. Do not assume a successful compile means the overlay is injected.


## App build with Theos
```sh
cd App
make
```
Theos creates an app bundle under `.theos/obj/`. Signing/exporting an installable IPA is a separate step.


## v1.1 icon update
- Added the supplied PCMxIOS artwork as `AppIcon@2x.png` and `AppIcon@3x.png`.
- Registered both icon sizes in the app Info.plist and Theos app resources.
- This update adds the app icon only; it does not itself create an IPA.
- Build/sign the app target separately to install it on the iPhone.


## v1.2
- Added working in-app controls for menu preference, game profile, bubble size and color.
- Preferences persist locally using NSUserDefaults.
- These controls are not yet bridged to the DEB tweak; overlay activation in other apps is not implemented by this app-only update.
