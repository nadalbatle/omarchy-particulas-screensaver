# Partículas

A screensaver for [Omarchy](https://omarchy.org): 24,000 particles in your theme's accent color gather into the Omarchy wordmark, scatter, and form a different figure every time.

![Partículas](preview.gif)

There are 24 figures, one every 20 seconds: a whirl, Saturn, a double helix, a trefoil knot, a sea, a spiral galaxy, a beating heart, a torus, infinity, nested cubes, a tornado, a flower, an atom, a butterfly, an hourglass, fireworks, a jellyfish, a Möbius strip, a Christmas tree, a star, a globe, a pixel alien, a cup of coffee and a rocket. The whole tour takes eight minutes and repeats without a seam.

Everything moves in one vertex shader, so the CPU has next to nothing to do. On an M1 at 4K a frame takes the GPU about 2 ms, at 30 frames a second.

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
- The plugin uses the compiled `.qsb` files. After editing a shader, rebuild them:

```bash
for f in particulas.vert particulas.frag; do /usr/lib/qt6/bin/qsb --qt6 -o $f.qsb $f; done
```

## License

[MIT](LICENSE). The wordmark's shape comes from the logo that ships with Omarchy. This is a community project, not an official Omarchy one.
