# localhost'nt

A small native macOS menu-bar utility that finds processes listening on local TCP ports and stops them with one click.

## Run it

1. Open `localhostnt.xcodeproj` in Xcode 15 or newer.
2. Select the **localhostnt** scheme and your Mac as the run destination.
3. In **Signing & Capabilities**, choose your development team if Xcode requests one.
4. Build and run. The app appears only in the menu bar.

The target intentionally does **not** enable App Sandbox. Sandboxed apps cannot generally inspect unrelated processes with `lsof` or signal them. `LSUIElement` is set to `YES` in `Info.plist`, so no Dock icon is shown.

## Create the app automatically

The repository includes the same build-script workflow as Tricky Mouse:

```bash
# Produce dist/localhost'nt.app
make app

# Build it and launch it immediately
make run
```

You can also invoke `./scripts/build-app.sh` directly. It performs a Release build, copies the finished bundle into `dist`, ad-hoc signs it, and verifies the signature. No Apple developer team is required for this local build.

## How it works

- Runs `/usr/sbin/lsof -nP -iTCP -sTCP:LISTEN -Fpcn` away from the main thread.
- Reads each process command using `/bin/ps` and displays every listening TCP endpoint sorted by port.
- Sends `SIGTERM` first. If the process is still alive after 900 ms, it sends `SIGKILL` and rescans.
- Process ownership and macOS permissions still apply; the app cannot terminate processes owned by another user without elevated privileges.

Deployment target: macOS 13.0+

## License

This project is available under the [MIT License](LICENSE). Copyright © 2026 lorisk1210.
