# Resonance

![Resonance Bloom mode with the Ember palette](previews/bloom.png)

Resonance visualizes the audio playing through your default desktop output on Linux.
It uses the output monitor provided by PipeWire’s PulseAudio server or PulseAudio.
Press **Reconnect** after changing outputs if the visualization stays on the old device.

| Key | Mode |
| --- | --- |
| 1 | Spectrum |
| 2 | Waveform |
| 3 | Orbit |
| 4 | Tunnel |
| 5 | Particles |
| 6 | Waterfall |
| 7 | Terrain |
| 8 | Bloom |

Use **← / →** to cycle through modes and **P** to switch color palettes. Press **F** or double-click the visualization
to toggle fullscreen. Press **Esc** to leave fullscreen. **Demo** supplies a silent
test signal when you want to see the modes without playing anything.

## Build and run

On Arch, install the build dependencies `base-devel cmake qt6-base qt6-declarative qt6-svg`.
System audio capture requires `parec` from `libpulse` and a running PulseAudio-compatible server.

```sh
bin/build
bin/test
./build/resonance
```

To add Resonance to your app launcher, run `cmake --install build --prefix ~/.local`.
