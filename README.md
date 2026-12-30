# Partículas

A screensaver for [Omarchy](https://omarchy.org): 24,000 particles in your theme's accent color gather into the Omarchy wordmark, scatter, and form a different figure every time.

![Partículas](preview.gif)

There are 24 figures, one every 20 seconds: a whirl, Saturn, a double helix, a trefoil knot, a sea, a spiral galaxy, a beating heart, a torus, infinity, nested cubes, a tornado, a flower, an atom, a butterfly, an hourglass, fireworks, a jellyfish, a Möbius strip, a Christmas tree, a star, a globe, a pixel alien, a cup of coffee and a rocket. The whole tour takes eight minutes and repeats without a seam.

Everything moves in one vertex shader, so the CPU has next to nothing to do. On an M1 it uses about 2% of one CPU core.

It adapts to the computer: it starts at 60 frames a second, counts the frames that really reach the screen, and steps down to 30 and then 24 if the machine can't keep up. It also fits any display: figures shrink to fit narrow and portrait ones, and the widest ones stretch across ultrawides.

## Install as your screensaver (recommended)

This makes it the screensaver Omarchy shows when the computer is idle, and shows it right away:

```bash
omarchy screensaver install https://github.com/nadalbatle/omarchy-particulas-screensaver
```

It is then under Appearance > Screensaver with the others. To remove it:

```bash
omarchy screensaver remove particulas
```

## Install as a shell plugin

The plugin only shows the particles when you ask. It does not change your idle screensaver, and it writes no configuration of its own.

```bash
omarchy plugin add https://github.com/nadalbatle/omarchy-particulas-screensaver --enable
omarchy-shell shell summon io.github.nadalbatle.particulas '{}'
```

Any key, click, scroll or mouse movement dismisses it. To remove it:

```bash
omarchy plugin remove io.github.nadalbatle.particulas
```

## Dependencies

None beyond Omarchy itself. It makes no network requests. The plugin runs one command, `omarchy-theme-color --all`, to read the current theme's colors.

## Changing it

- The figures are in `figure()` in `particulas.vert`, one branch each.
- `letras.png` holds the point each particle flies to: the wordmark in the top half, the alien in the bottom half, one pixel per particle.
- `Screensaver.qml` loads the compiled `.qsb` files, so rebuild them after editing a shader (see below).

## Compiled shaders

`particulas.vert.qsb` and `particulas.frag.qsb` are compiled from `particulas.vert` and `particulas.frag` in this repository, and from nothing else. [`build-shaders.sh`](build-shaders.sh) is the whole build: it runs Qt's `qsb --qt6` on each source.

The shipped files were built with `qsb 6.12.1`, from Arch's `qt6-shadertools 6.12.1-1`. The output is reproducible, so you can check that they match their sources:

```bash
./build-shaders.sh --check
```

It compiles both into a temporary folder, compares them byte for byte with the shipped files, and exits with an error if either differs. Another version of `qsb` may produce different bytes from the same source.

| File | SHA-256 |
|---|---|
| `particulas.vert` | `49a14c7ec71b63ebf48446b206f99647567d6e746be2e73487201552fd1bdeac` |
| `particulas.vert.qsb` | `3ad7ef8e11009a945ccab645028164dce2935af6a13d4131aaf2bcf482bc60c2` |
| `particulas.frag` | `5bcd2b6da47713bbf2872a496e980efe2251cbaa9a19ff645868a77b2afd6600` |
| `particulas.frag.qsb` | `7dffa233f1eeb487f00836d21b8df025065d805cc8f10c6be6ec8e30e62cd35e` |

To rebuild them in place, run `./build-shaders.sh`. The script is only for development; neither the screensaver nor the plugin runs it.

## License

[MIT](LICENSE). The wordmark's shape comes from the logo that ships with Omarchy. This is a community project, not an official Omarchy one.
