# Troubleshooting

## macOS does not open the app

See [Install](../README.md#disk-image). **Open Anyway** only appears after you have tried to open the app.

## The panel says "Permission needed"

1. Open **System Settings > Privacy & Security > Screen & System Audio Recording**.
2. Switch on Spatiality under **System Audio Recording Only**.

If it is already on and the app still hears nothing, reset the permission and open the app again:

```sh
tccutil reset AudioCapture np.com.sushanshakya.spatiality
```

## There is no spatial sound

- Is something playing, and are headphones the output? On speakers the tiles are dimmed.
- Is the switch of that app on in the panel?
- Music, TV, Safari, Podcasts and QuickTime Player are left alone, because macOS plays spatial audio for them. Switch them on in the panel if you prefer this app.
- An app that uses the microphone is treated as a call and left alone.

## Control Center shows no modes

- Something has to play first. The menu goes away 30 seconds after the sound stops.
- The menu needs AirPods or Beats that support it. With other headphones, use Off and Fixed in the panel.
- After a macOS update this part can break. Please [open an issue](https://github.com/sushanshakya77/spatiality/issues/new/choose) with your macOS version.

## Head Tracked does not follow my head

- Allow Spatiality in **System Settings > Privacy & Security > Motion & Fitness**.
- Look straight ahead and choose **••• > Recenter Head Tracking**.
- Head tracking needs AirPods or Beats that support it. With other headphones you hear Fixed, and the panel says so.

## I hear an echo or everything twice

Another app that processes system sound is running. Quit one of them.

## Uninstall

With Homebrew: `brew uninstall --zap --cask spatiality`

Otherwise quit the app, move it to the Trash and run:

```sh
defaults delete np.com.sushanshakya.spatiality
tccutil reset All np.com.sushanshakya.spatiality
```
