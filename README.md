# Resonance

Resonance visualizes the audio playing through your default desktop output on Linux.
It uses the output monitor provided by PipeWire’s PulseAudio server or PulseAudio.
Press **Reconnect** after changing outputs if the visualization stays on the old device.

![Resonance running in silent demo mode](preview.png)

## Install on Omarchy

The Quickshell bar widget launches the included Qt app. **Build and install the app once before using the widget.** Install the Arch dependencies listed under Build and run, then run these commands from a directory where you keep source code.

```sh
git clone https://github.com/TwitchyZombie/resonance.git
cd resonance
bin/build
cmake --install build --prefix "$HOME/.local"
omarchy plugin add https://github.com/TwitchyZombie/resonance.git --enable
```

Add Resonance to your bar in Omarchy settings if needed. Click the music note to visualize desktop audio or right-click for a silent demo. The widget launches `~/.local/bin/resonance` and never builds software or edits your settings. Rebuild and reinstall the app after pulling app updates.

## Remove

```sh
omarchy plugin remove io.github.twitchyzombie.resonance
```

To also uninstall the locally built app, remove the following files under `~/.local/`.

- `bin/resonance`
- `share/applications/resonance.desktop`
- `share/icons/hicolor/scalable/apps/resonance.svg`
- `share/licenses/resonance/LICENSE`

## Modes

| Key | Mode |
| --- | --- |
| 1 | Spectrum |
| 2 | Waveform |
| 3 | Orbit |
| N | Ninja Run |
| B | Bongo Gorilla |
| R | Rex Footprint |
| C | Storm Clouds |
| W | Rainbow Rain |
| L | Midnight Lighthouse |
| X | Aftershock |
| H | Harvest Night |
| G | Firefly Hollow |
| J | Christmas Eve |
| M | Christmas Morning |
| S | Shark Attack |

**Ninja Run** follows a masked rooftop runner with a sheathed sword. The camera trades the lead with the
runner as bass hits push him into a faster sprint. **Bongo Gorilla** plays two drums
with hands driven by separate frequency ranges, surrounded by neon jungle outlines
that flash to the music. **Rex Footprint** fills a muddy three-toed track with water that ripples on bass hits. **Storm Clouds** lights up dark cloud banks
and occasionally reveals a forked lightning bolt. Enable **Window overlay** to
watch through a framed window, including in fullscreen. **Rainbow Rain** brings
white clouds and a beat-driven rainbow to the same rainy farmhouse scene.
**Midnight Lighthouse** sweeps a beam across dark water while bass hits send waves toward the rocks.
Enable **Moon pulse** to change the moon’s color and phase on bass hits.
**Aftershock** shows a fast descent and impact, followed by a shockwave that
levels a distant city skyline before reaching the foreground farmhouse and windmill.
Oversized neon rain falls throughout the scene at a beat-driven pace.
**Harvest Night** brings a moonlit cornfield, scarecrow, crows, jack-o’-lanterns,
and a beat-reactive campfire to the farmhouse. Corn rows, pumpkin candles,
and sparks react to different frequency bands, with a crow that takes off on
strong bass hits. A witch occasionally crosses the moon.
**Firefly Hollow** looks out over the farmhouse at summer dusk. Bass widens the
pond ripples, and higher frequencies brighten fireflies over the cattails. On bass
pulses, frogs take turns puffing up and lighting their throats on the lily pads.
**Christmas Eve** brings snow-covered evergreens, a Christmas tree in the farmhouse
window, and music-reactive lights on the house and windmill. Santa and his reindeer
fly in, land on the snowy roof by the chimney, then take off again. Tiny elves
peek out of the farmhouse window and chimney. Turn on **Window overlay** to see
another elf peek over the sill.
**Christmas Morning** moves inside the farmhouse. The fireplace and Christmas
lights respond to bass hits, and an elf peeks out of a present on the mantel.
A clock inside the wreath shows local time, a cat chases an elf across the rug,
and Santa has left a bite in one of the cookies beside the hearth.

**Shark Attack** follows a dorsal fin across a choppy sea before the shark breaches.
Bass and volume drive the waves and spray.

**Old farm house style** is the name for the hand-drawn look of Storm Clouds,
Rainbow Rain, Midnight Lighthouse, Harvest Night, Firefly Hollow, Christmas Eve, and Christmas Morning. It uses layered scenery,
simple silhouettes, soft light, and small details that respond to music.
The optional wooden window frame makes the view feel like it’s seen from indoors.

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

## License

[MIT](LICENSE)
