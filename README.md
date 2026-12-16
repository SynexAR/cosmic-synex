# cosmic-synex

*Español: [README.es.md](README.es.md)*

Patches and packaging tooling for the **COSMIC** desktop on **Synex GNU/Linux**.

This repository **does not contain COSMIC's source code**. It only holds the patches that adapt COSMIC for Debian/Synex and the scripts that automate downloading, patching and building it. COSMIC's source is fetched from [System76's official repository](https://github.com/pop-os/cosmic-epoch) at build time.

## What it solves

COSMIC is officially packaged for Pop!_OS (Ubuntu base). These patches adapt that packaging to Debian, replacing Pop ecosystem dependencies that don't exist in Debian, and apply Synex's visual identity:

- `pop-fonts` -> `fonts-inter`
- `pop-sound-theme` -> `sound-theme-freedesktop`
- `appstream-data-pop` -> `appstream`
- Debian packaging for `cosmic-sound-theme`, which upstream does not provide.
- Synex identity: orange accent (v1 and v2 theme schemas), Inter/Hack typefaces, Synex wallpaper in both light and dark modes, and dock favorites.
- Theme bundles ("Constellations"): the `cosmic-dark` and `cosmic-light` bundles are generated from the Synex defaults, so selecting or restoring them keeps the Synex identity.

## Structure

```
cosmic-synex/
├── README.md
├── README.es.md
├── apply-patches.sh            # clones COSMIC and cosmic-theme-bundles, applies the patches and generates the bundles
├── generate-theme-bundles.sh   # generates the cosmic-dark/cosmic-light bundles from the patched defaults
├── build-cosmic-debs.sh        # builds the .deb packages
└── patches/                    # one patch per modified component
    ├── cosmic-applets.patch
    ├── cosmic-bg.patch
    ├── cosmic-session.patch
    ├── cosmic-settings.patch
    ├── cosmic-settings-daemon.patch
    ├── cosmic-sound-theme.patch
    ├── cosmic-store.patch
    └── cosmic-theme-bundles.patch
```

## Usage

Requirements:

- `git` with `user.name` and `user.email` configured (`apply-patches.sh` uses `git am`, which creates commits).
- `git-lfs`: `cosmic-theme-bundles` stores its backgrounds in Git LFS.
- The Debian packaging tools: `devscripts`, `equivs`, `dpkg-dev`.
- The Rust toolchain, via `rustup`.
- A version of `just` that supports modules (`mod` / `module::recipe`). If your distribution's version is too old, install it with `cargo install just` and make sure `~/.cargo/bin` comes before `/usr/bin` in your `PATH`.

```bash
# 1. Clone this repository
git clone https://github.com/SynexAR/cosmic-synex.git
cd cosmic-synex

# 2. Download COSMIC, apply the patches and generate the bundles
./apply-patches.sh

# 3. Build the .deb packages
cp build-cosmic-debs.sh cosmic-epoch/
cd cosmic-epoch
./build-cosmic-debs.sh
```

The resulting packages are placed in `cosmic-epoch/synex-debs/`.

## Version

The patches are generated against the **`epoch-1.12.0`** tag of cosmic-epoch. The target version is defined by the `COSMIC_TAG` variable in `apply-patches.sh`.

`cosmic-theme-bundles` is not a submodule of cosmic-epoch: it is cloned separately, pinned to the commit defined by the `BUNDLES_COMMIT` variable in `apply-patches.sh`.

The same scripts serve both Synex branches: stable and semi-rolling. This repository always tracks the most recent packaged COSMIC version, which is released to semi-rolling first and later promoted to stable.

All packages are versioned by the superproject tag, not by each component's internal changelog:

- Stable: `X.Y.Z+synexN`
- Semi-rolling: `X.Y.Z+synexN+srN`

The version is applied at build time via `dch`, defined in the `SYNEX_VERSION` variable of `build-cosmic-debs.sh`. To build for stable, drop the `+srN` suffix. To use your own versioning, edit that variable. To rebuild an older version, check out the corresponding git tag (`synex-cosmic-X.Y.Z`).

## Maintenance

When a new COSMIC version is released:

1. Update `COSMIC_TAG` in `apply-patches.sh` to the new tag and, if needed, `BUNDLES_COMMIT` to the `cosmic-theme-bundles` commit that goes with that release.
2. Run `apply-patches.sh`. If a patch doesn't apply cleanly (because upstream changed the same lines), `git am` will report it for manual resolution.
3. Resolve, regenerate the affected patch with `git format-patch`, and rebuild.

The `cosmic-dark` and `cosmic-light` bundles are generated automatically at the end of `apply-patches.sh`, only when every patch applied. If you regenerate a `cosmic-settings` or `cosmic-bg` patch by hand, generate them again:

```bash
./generate-theme-bundles.sh /path/to/cosmic-epoch
```

## Additional packages

COSMIC depends on two packages from the Pop!_OS ecosystem that are not available in Debian. They are built unmodified from their upstream sources and are not part of this patch set:

- **pop-icon-theme** — built from https://github.com/pop-os/icon-theme
- **adw-gtk3** — built from https://github.com/pop-os/adw-gtk3

Build these separately and include them in your package repository alongside the patched COSMIC components.

The Synex theme bundles use the wallpaper from **synex-cosmic-wallpapers**, which `cosmic-theme-bundles` depends on.

## License

The patches are released under the same license as the COSMIC components they modify (GPL-3.0). COSMIC's source code belongs to System76 and retains its respective licenses.

---

Maintained by the [Synex](https://synex.ar) team.
