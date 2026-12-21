# Cinder Sky

A train rolls into the canyon at dusk. The headlight settles against the copper rails, the last coach stops at the depot, and the final frame becomes your wallpaper.

![Cinder Sky on Omarchy with a canyon railway and airship at dusk, theme notes in Omawrite, source in Neovim and a frame from the intro in mpv](preview.png)

Dark navy · warm ivory · turquoise signal lights · copper borders

## Choose your edition

**Omarchy theme** · The palette, a 2880 × 1920 wallpaper and the nine-second [Canyon Depot cinematic](backgrounds/intros/0-cinder-sky.mp4). Omarchy plays the intro when background intros are enabled.

**[Complete edition](https://github.com/nismerf/omarchy-cinder-sky-theme/releases/latest/download/cinder-sky-complete.tar.gz)** · Everything above, plus the [agent signal lamps](#light-the-signal-lamps), the Twin Crescents live screensaver and the Night Crossing film. [Watch the 26-second demo](https://github.com/nismerf/omarchy-cinder-sky-theme/releases/latest/download/cinder-sky-demo.mp4).

## Install the theme

Back up any existing local theme named `cinder-sky` first. Omarchy can replace its directory on install.

```sh
omarchy theme install https://github.com/nismerf/omarchy-cinder-sky-theme
```

## Light the signal lamps

Look above the signal box roof behind the train. The three lamps are violet, amber and teal from left to right. The signal bar disappears when the last job ends.

Download and unpack the [complete edition](https://github.com/nismerf/omarchy-cinder-sky-theme/releases/latest/download/cinder-sky-complete.tar.gz) for the optional hooks. The registry installs the palette, wallpaper and intro separately. Use Omarchy Shell with OWE, Quickshell, jq and util-linux. Review the scripts first. From the folder containing `cinder-run`, enable the plugin once and try three overlapping jobs.

```bash
bash enable-signals.sh
bash cinder-run violet sleep 24 &
bash cinder-run amber sleep 16 &
bash cinder-run teal sleep 8 &
wait
```

Uncover the desktop after the opening finishes. The lights or flags should drop out one by one. [Connect an agent or build command](HOOKS.md) to keep the same colours across all three themes.

### Wallpaper and opening

Use `backgrounds/0-cinder-sky.png` with `backgrounds/intros/0-cinder-sky.mp4`. Switch from another theme with background intros enabled. The plugin waits for that exact still. If the indicators stay dark, check the selected image and movie.

```bash
omarchy-shell shell selectedBackground
omarchy-theme-bg-boot-intro --resolve-only
```

Disable activity with `omarchy-plugin-disable nismerf.cinder-sky`. The wallpaper and intro work independently.

## After dark

The view moves to the airship deck. A train crosses the high bridge below, lights flicker in town and a second airship drifts past the moons. Each 132-second cycle varies the traffic and weather. The scene runs locally in Quickshell and falls back to a 36-second film if the live scene cannot render.

Omarchy’s registry installs the theme and cinematic. To add the screensaver, download the complete edition, extract it and follow its README. If you already have the theme, skip the theme step. The optional idle launcher runs user code, so review it first.

## License

Code, palette and documentation © 2026 nismerf, MIT. Original art and films by nismerf, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). See [LICENSE](LICENSE) for the full terms. Third-party credits accompany the live screensaver.
