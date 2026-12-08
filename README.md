# Modafin

A tiny macOS menu bar app that keeps your Mac awake — **even with the lid closed**.

Modafin toggles the system-wide `pmset disablesleep` setting, so the Mac never enters sleep mode while it is enabled, whether the screen is open or shut. Handy for long downloads, builds, remote sessions, or running a MacBook in your bag.

## Why "Modafin"?

The name comes from **Modafinil**, a medication that promotes wakefulness and fights drowsiness. Modafin does the same for your Mac.

## Features

- Menu bar icon shows the current state: ☾ sleep allowed, ☀ sleep blocked.
- One click to block or allow sleep (asks for an administrator password).
- Choosing **Quit** restores normal sleep before exiting, so you never leave your Mac stuck awake by accident.
- Universal binary (Apple Silicon + Intel), macOS 12 or later.

## Build

Requires Xcode Command Line Tools.

```sh
./build.sh
open .build/Modafin.app
```

## Project layout

- `Sources/ModafinApp.swift` — menu bar icon and menu logic.
- `Sources/SleepSetting.swift` — reads and changes the `pmset` setting.
- `Resources/` — bundle metadata and the prebuilt app icon.
- `Tools/MakeIcon.swift` — code that draws the app icon.

## Note

While sleep is blocked with the lid closed, keep an eye on heat and battery — the Mac keeps running at full power.

## License

[MIT](LICENSE) © 2026 Essam ([EssamSoft](https://github.com/EssamSoft))
