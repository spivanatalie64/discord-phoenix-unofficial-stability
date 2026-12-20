# discord-phoenix-unofficial-stability

Unofficial repackage of Discord Phoenix (the development-channel desktop client)
that is actually complete and stable on Arch/AcreetionOS.

```
pkgname = discord-phoenix-unofficial-stability
```

Built output: `discord-phoenix-unofficial-stability-2.0.101686-1-x86_64.pkg.tar.zst`
published in the `personal` repo at <https://iso.acreetionos.org/personal/>.

## What makes it "unofficial"

Discord's development channel publishes a brotli'd `full.distro`. Building from
that stock archive and running [DiscordPhoenixPatcher][patcher] (pinned commit)
in `prepare()` removes the alpha account access gate and enables the
**Experiments**, **Build Overrides** and **Developer Options** panels in
Settings. `check()` asserts the patched `bin/discord-phoenix` matches a pinned
sha256, because the patcher only *warns* when the Experiments patch misses.

[patcher]: https://github.com/Vendicated/DiscordPhoenixPatcher

The old `discord-phoenix-alpha` package was built from a `linux-x64.zip` that
was already this patcher's output (4 bytes differ from Discord's official
2.0.101686 host) without recording that anywhere. This package replaces it:
`provides`/`replaces`/`conflicts` cover `discord-phoenix-alpha` and the other
Phoenix packages, so `pacman -S` swaps it in cleanly.

## What this package changes vs. `discord-phoenix-alpha`

### Feature completeness

Everything the app probes for or `dlopen()`s at start-up is now a hard
dependency instead of an `optdepends` entry. With alpha, a plain `pacman -S`
installed a Phoenix that silently turned features off (the app itself shows
"Some features are off because their libraries aren't installed: …").

Added to `depends`:

| dependency | why |
| --- | --- |
| `gstreamer`, `gst-plugins-base`, `gst-plugins-base-libs`, `gst-plugins-good`, `gst-plugins-bad`, `gst-plugins-bad-libs`, `gst-plugins-ugly`, `gst-libav` | Video playback probe; `gst-libav` is the system AAC decoder; mp4/hls demuxers and parsers come from good/bad |
| `gst-plugin-va`, `gst-plugin-dav1d` | `vah264dec`/`vah265dec` hardware decoders the app ranks, and the AV1 `dav1ddec` software fallback (both were missing → "Video decoder fell back to software", "no allowed decoder … for a video stream's codec") |
| `libva`, `intel-media-driver`, `vulkan-intel`, `vulkan-radeon`, `vulkan-icd-loader` | VA-API decode and the Vulkan Video probe (`vulkan-vaapi`); `mesa` already provides `libva-mesa-driver` and libgbm |
| `libglvnd`, `wayland` | `libEGL.so.1` / Wayland client in the app's runtime library check |
| `libpipewire`, `pipewire` | PipeWire audio capture, camera and Wayland screen capture |
| `rtkit` | real-time audio threads; without it the log fills with `engine real-time hooks failed; using rtkit` / `ServiceUnknown: org.freedesktop.RealtimeKit1` and xruns. rtkit's D-Bus service file activates `rtkit-daemon.service` on demand, so no service enablement is shipped |
| `xdg-desktop-portal`, `xdg-desktop-portal-gtk` | screen sharing, screenshots, global shortcuts (gtk is the desktop-independent backend fallback) |
| `gnome-keyring` | Secret Service login storage when the session has no other keyring |
| `xdg-utils` | opening `http(s)` links (`launcher=xdg-open`) |

The `.desktop` file now declares `MimeType=x-scheme-handler/discord;` so
`discord://` links from the browser route to Phoenix (alpha had none).

### Stability and speed

- `/usr/bin/discord-phoenix` is a wrapper script instead of a symlink. It execs
  `/opt/discord-phoenix/bin/discord-phoenix` in place (so `RUNPATH
  $ORIGIN/../lib/discord-phoenix` and CEF discovery still work) and forwards all
  arguments (`discord://` URLs, `--share-text`, `--share-files`, single-instance
  hand-off).
- It defaults `MALLOC_ARENA_MAX=2` (only if unset). The host is a ~50-thread
  Rust process; its diagnostics dump showed `malloc_os_bytes: 88 MB` with
  `malloc_free_bytes: 74 MB` — glibc keeping ~84% of the host heap as
  free-but-retained arenas — while `perf-run.json` records an `oom_kills` entry
  and `critical_memory_warnings=1`.
- `rtkit` + the VA-API/GStreamer plugins above are the big runtime wins:
  real-time audio scheduling, hardware video decode and AV1 software decode.

### What this package does *not* do

- **No Chromium/CEF command-line flags.** Tested: the app does not forward
  extra argv to CEF (`--log-file=…` never creates a file), so the wrapper adds
  none — passing them would be cargo-culture.
- **Does not touch user data.** No profile defaults, no cache deletion, no
  post-install script. `--secrets`, theme, etc. stay the app's own settings.
- **Does not patch upstream binary bugs**: the `Arial` font lookup warning
  (fontconfig resolves Arial → Arimo, the app does not consult aliases), the
  wgpu `StagingBelt staging buffer is still mapped` validation error, or the
  `vulkan-vaapi` encoder init failure on Comet Lake iGPU. Those need upstream.

## Build

```sh
makepkg --noconfirm        # needs brotli, nodejs >= 24, desktop-file-utils
makepkg --printsrcinfo > .SRCINFO
```

`prepare()` downloads nothing itself: makepkg fetches the pinned official
`full.distro` (sha256 in `sha256sums`) and the pinned patcher archive, verifies
both, then applies the patch in ~13 s. Resulting package is ~400 MB zstd.

## Verify

```sh
makepkg --noconfirm          # runs check(): desktop file, launcher syntax,
                             # patched host sha256, payload files, ldd clean
# smoke-test an isolated profile without touching the real one:
mkdir -p /tmp/phoenix-check
xvfb-run -a env XDG_CONFIG_HOME=/tmp/phoenix-check discord-phoenix
```

The app logs to `$XDG_CONFIG_HOME/discord-phoenix/logs/discord-desktop.log`
(or `~/.local/state/discord-phoenix/logs` when `XDG_STATE_HOME` is set).

## Install

```sh
sudo pacman -U discord-phoenix-unofficial-stability-2.0.101686-1-x86_64.pkg.tar.zst
```

Pacman removes `discord-phoenix-alpha` (file conflict on `/opt/discord-phoenix`
and `/usr/bin/discord-phoenix`) and installs the full dependency set. A session
restart (or re-login) is needed for `rtkit-daemon.service` activation and the
new MIME association to be picked up by the desktop.

## Versions

- `2.0.101686-1` — first release; upstream development build 2.0.101686,
  patcher `3f3e5e4f73781f2b603329fd8400b7642d146d67`.
- Upstream is already at 2.0.101991; bumping is a separate change (new
  `full.distro` sha256 and new `_patched_bin_sha256`).
