# Contributing

Thank you for helping. Small, focused changes are the easiest to review. Please open an issue before you start on something large.

## Set up

You need a Mac with Apple silicon, macOS 26 or later and Xcode 26 or later. There are no package dependencies.

```sh
./scripts/test.sh                        # all tests, about 15 seconds
./scripts/test.sh --filter PanelTests    # one suite
./scripts/build.sh                       # build/Spatiality.app
./scripts/build.sh install               # also replaces the copy in Applications
```

macOS ties the audio permission to the signature. Run `./scripts/make-certificate.sh` once to create a certificate of your own, or macOS asks again after every build. The key stays outside the project. Never share it.

Logs: `/usr/bin/log show --last 5m --info --predicate 'subsystem == "np.com.sushanshakya.spatiality"'`

## Where things are

| Path | What |
|---|---|
| `Sources/SpatialCore` | The audio engine in C: stereo to 5.1, Apple's spatial mixer, loudness and limiter |
| `Sources/Spatiality/CaptureSession.swift` | Receives the sound of other apps and plays the result |
| `Sources/Spatiality/Pipeline.swift` | Decides when to capture what |
| `Sources/Spatiality/SpatialMenu.swift` | The Control Center menu |
| `Sources/Spatiality/ContentView.swift` | The panel |

## Audio thread

`ssa_engine_ioproc` and the `*_process` functions run on the audio thread. One slow call there is an audible gap.

- No allocation, locks, logging, file access, Swift or Objective-C.
- Pass values between threads only through the atomics in `ssa_engine`.
- Glide to new values, because a jump is audible as a click.
- Never replace the sound of an app before real audio has arrived. Without permission macOS delivers silence, not an error.

## Pitfalls

- macOS chooses the old or new design by the SDK version in the binary. Swift packages record the minimum macOS there, so `build.sh` sets it for the linker.
- `security find-identity -v` also lists revoked certificates, and macOS reports an app signed with one as malware. `build.sh` checks for that.
- After the sound stops, the app stays in Control Center for 30 seconds.
- Quit similar apps before testing.

## Pull requests

- Add a test for changed behavior where that is possible.
- For anything you can hear or see, say what you tried, on which Mac, macOS version and headphones.
- Use titles such as `fix: keep the mode after sleep`.
- Leave the version and changelog to the maintainer.

Contributions are accepted under the [Apache License 2.0](LICENSE.md).
