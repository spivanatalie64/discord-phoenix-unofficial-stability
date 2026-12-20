# Maintainer: Natalie Spiva <spivanatalie64> (AcreetionOS)
#
# discord-phoenix-unofficial-stability: the unofficial Phoenix build.
#
# Discord's development channel ships a brotli'd full.distro; Vendicated's
# DiscordPhoenixPatcher (pinned below) removes the alpha account access gate
# and enables the Experiments, Build Overrides and Developer Options panels in
# Settings. The old discord-phoenix-alpha package was built from a linux-x64 zip
# that already had those 4 patched bytes baked in without saying so; here the
# patch is applied from the stock Discord artifact at build time, verified, and
# the rest of the package makes the client actually complete and stable:
#   - every runtime library the app probes (GStreamer stack, VA-API/Vulkan
#     drivers, PipeWire, portals, keyring, xdg-utils, rtkit) is a hard dep, not
#     an optdep, so a plain `pacman -S` does not ship a client with video
#     playback, hardware video and screen sharing turned off;
#   - rtkit is what the media engine asks for real-time audio threads (logs
#     showed "real-time hooks failed; using rtkit" and ServiceUnknown for
#     org.freedesktop.RealtimeKit1 because the daemon was not installed);
#   - the launcher sets MALLOC_ARENA_MAX=2, keeping the host's per-thread glibc
#     arenas from holding ~84% of its malloc heap free (see the script);
#   - the desktop entry carries MimeType=x-scheme-handler/discord so links from
#     the browser reach Phoenix.
#
# Everything the app dlopen()s or probes at startup was checked against the
# strings in bin/discord-phoenix and lib/discord-phoenix/*, not guessed.
pkgname=discord-phoenix-unofficial-stability
pkgver=2.0.101686
pkgrel=1
# Pinned patcher revision. The patcher repo has no license file, so it is
# fetched at build time instead of vendored here.
_patcher_commit=3f3e5e4f73781f2b603329fd8400b7642d146d67
# sha256 of bin/discord-phoenix after patchDesktop runs: checked in check() so
# a silently-skipped Experiments patch (the patcher only warns) cannot ship.
_patched_bin_sha256=3eca16cabb136b755d6d1ccbb3e312e0aa5070b6d3418a464cc1ac312970fa6e
pkgdesc="Discord Phoenix (development channel) desktop client, unofficial patched build with the complete runtime feature set"
arch=('x86_64')
url="https://github.com/Vendicated/DiscordPhoenixPatcher"
# Discord ships proprietary binaries plus the bundled third-party notices; the
# notices go into /usr/share/licenses like every other prebuilt package.
license=('LicenseRef-custom')
# First group: the original ldd-derived list from discord-phoenix-alpha (the 5
# ELF payloads link these). Second group: the libraries the app dlopen()s or
# checks for at start-up, which alpha left out of the hard deps.
depends=(
  'alsa-lib'
  'at-spi2-core'
  'avahi'
  'brotli'
  'bzip2'
  'cairo'
  'dbus'
  'expat'
  'flac'
  'fontconfig'
  'freetype2'
  'fribidi'
  'glib2'
  'glibc'
  'gmp'
  'gnutls'
  'graphite'
  'harfbuzz'
  'hicolor-icon-theme'
  'lame'
  'leancrypto'
  'libasyncns'
  'libcups'
  'libdatrie'
  'libdrm'
  'libffi'
  'libgcc'
  'libidn2'
  'libogg'
  'libp11-kit'
  'libpng'
  'libpulse'
  'libsndfile'
  'libstdc++'
  'libsystemd'
  'libtasn1'
  'libthai'
  'libunistring'
  'libvorbis'
  'libx11'
  'libxau'
  'libxcb'
  'libxcomposite'
  'libxdamage'
  'libxdmcp'
  'libxext'
  'libxfixes'
  'libxi'
  'libxkbcommon'
  'libxkbcommon-x11'
  'libxrandr'
  'libxrender'
  'mesa'
  'mpg123'
  'nettle'
  'nspr'
  'nss'
  'opus'
  'pango'
  'pcre2'
  'pixman'
  'util-linux-libs'
  'zlib'
  # GStreamer: the app's runtime probe turns Video playback off without it.
  # va plugin supplies the vah264dec/vah265dec hardware decoders it ranks, and
  # dav1d the AV1 software fallback (libgstlibav.so in gst-libav does AAC).
  'gst-libav'
  'gst-plugin-dav1d'
  'gst-plugin-va'
  'gst-plugins-bad'
  'gst-plugins-bad-libs'
  'gst-plugins-base'
  'gst-plugins-base-libs'
  'gst-plugins-good'
  'gst-plugins-ugly'
  'gstreamer'
  # libva/libva-drm + libEGL/libgbm: the "runtime libraries" notice lists these
  # by soname; mesa already provides libgbm and libva-mesa-driver (AMD/Intel
  # via mesa).
  'libglvnd'
  'libva'
  # PipeWire client library and daemon: PipeWire audio capture, camera and
  # Wayland screen capture all go through libpipewire-0.3.so.0.
  'libpipewire'
  'pipewire'
  # Vulkan loader + the Vulkan Video ICDs the encoder/decoder probe asks for
  # (vulkan-vaapi on this laptop's Intel GPU).
  'vulkan-icd-loader'
  'vulkan-intel'
  'vulkan-radeon'
  'wayland'
  # VA-API userspace driver for Intel Gen 8+ (iHD). Mesa covers AMD/Intel
  # through its libva-mesa-driver provide.
  'intel-media-driver'
  # Real-time audio threads: media engine falls back to normal priority and
  # xruns when org.freedesktop.RealtimeKit1 is not activatable. rtkit's D-Bus
  # service file has SystemdService=rtkit-daemon.service, so the dependency is
  # enough for systemd to start the daemon on demand.
  'rtkit'
  # Portals for screen sharing / screenshots / global shortcuts; gtk is the
  # desktop-independent backend fallback (GNOME, KDE and Cinnamon ship their
  # own and coexist with it).
  'xdg-desktop-portal'
  'xdg-desktop-portal-gtk'
  # Secret Service provider for login persistence when the session has no
  # other keyring running.
  'gnome-keyring'
  # Links open through xdg-open ("launcher=xdg-open" in the app log).
  'xdg-utils'
)
optdepends=(
  'libva-intel-driver: VA-API hardware video on Intel Gen 4-8 GPUs'
  'noto-fonts-emoji: colour emoji font for UI text fallback'
)
makedepends=('brotli' 'nodejs' 'desktop-file-utils')
# Provides the alpha name so pacman can swap the old package out on update and
# anything depending on discord-phoenix is still satisfied. Must not sit next
# to any other Phoenix package: same /opt tree and same CEF runtime.
provides=('discord-phoenix' 'discord-phoenix-alpha')
conflicts=(
  'discord-phoenix'
  'discord-phoenix-alpha'
  'discord-phoenix-bin'
  'discord-phoenix-sunbird'
  'discord-phoenix-sunbird-bin'
  'discord-phoenix-sunbird-prerelease-bin'
)
replaces=('discord-phoenix-alpha')
options=('!strip' '!debug' '!lto')
# The payload is 1 GB of prebuilt binaries that barely compress; zstd -20 just
# burns an hour for a few percent, so keep the level moderate.
COMPRESSZST=(zstd -c -T0 -6 -)
# The official development build, not the pre-patched zip the alpha package
# used: makepkg verifies the sha256, then prepare() runs the pinned patcher on
# it. The node version guard in prepare() is why nodejs is a makedepend.
source=(
  "full.distro-${pkgver}::https://development.dl2.discordapp.net/distro/phoenix/development/linux/x64/${pkgver}/full.distro"
  "DiscordPhoenixPatcher-${_patcher_commit}.tar.gz::https://github.com/Vendicated/DiscordPhoenixPatcher/archive/${_patcher_commit}.tar.gz"
  'discord-phoenix.desktop'
  'discord-phoenix.sh'
  'com.discord.libdiscord-16.png'
  'com.discord.libdiscord-24.png'
  'com.discord.libdiscord-32.png'
  'com.discord.libdiscord-48.png'
  'com.discord.libdiscord-64.png'
  'com.discord.libdiscord-128.png'
  'com.discord.libdiscord-256.png'
  'com.discord.libdiscord-512.png'
)
sha256sums=(
  '253df6c909d67dcc0086a0ddc2b946dd1f8fbd455010093b89b55af6723a4e2c'
  '2aae2759ccbf1bd566936cedecfcb517d86fac50591a6d0ba55578ecf8843ae2'
  '22057f353db4a4fae3e36c04b46cea2b1aa76fe9e89c22c13f07d2d636d8d8a7'
  '8205528a54fd999df50d1b670ec85a9caae8d0cb0dfec5823e30fd755ba3e4c3'
  '161642680b20e55521d1fcabc9e4a6b8e6dd274b166c66b986b3b37ed4c68ffc'
  '3abf7f0dcce8d9eab71effc2970078fdfa8c67ed680da3153d2c9ede03636293'
  'd4eb411c53727780bc4bb5620b4830c33b5d76d8a8266c0fde564e21530b0800'
  '4063bc4aa0a697e5c405a87e3d3d1475054a641ec296482c14dd984cb379560a'
  'c64eaeb81908a3421ed7ba6da6cdd3077952d5f054a16357cac7abfc7e7558fe'
  'a3035879b73a7bd91385f29f5e26afb6375c1d4e448a29c718357efa0c6cd56a'
  'dcc1ecc14eef35bd1e518b9e1e1aaa0babe60bdf462d69d53de94d1b02f2d0fd'
  '59cb225ded53710e37dd2e1847e7c9e34ca497bc4887a28f0682be5421b7c107'
)

prepare() {
  cd "$srcdir"

  # patchDesktop.ts is TypeScript run through node's native type stripping,
  # which needs node >= 23.6 (the patcher README asks for 24). Call /usr/bin/node
  # explicitly: a login shell may pick up an older nvm node from PATH.
  local nodever
  nodever=$(/usr/bin/node -p 'process.versions.node.split(".")[0]')
  if (( nodever < 24 )); then
    error "/usr/bin/node is v$nodever; the patcher needs node >= 24"
    return 1
  fi

  rm -rf -- app
  # No --sha256: makepkg already verified the distro against sha256sums. The
  # patcher unpacks the brotli archive itself, patches both executables it
  # sees (bin/DiscordDevelopment, bin/discord-phoenix) and writes the tree in
  # the same layout Discord ships (bin, lib, share, DiscordDevelopment,
  # discord-packaging.json).
  /usr/bin/node "DiscordPhoenixPatcher-${_patcher_commit}/scripts/patchDesktop.ts" \
    --input "full.distro-${pkgver}" \
    --platform linux \
    --architecture x64 \
    --output "$srcdir/app"
}

check() {
  cd "$srcdir"

  desktop-file-validate discord-phoenix.desktop
  sh -n discord-phoenix.sh

  # The patcher downgrades a failed Experiments patch to a warning and exits 0,
  # so exit status alone does not prove the unofficial build. This is the
  # digest of the patched host for this pkgver; bump it with pkgver.
  echo "${_patched_bin_sha256}  app/bin/discord-phoenix" | sha256sum -c -

  # Catch an extraction/patch that silently produced a partial tree before it
  # turns into a 1 GB package with a missing runtime inside it.
  local f
  for f in DiscordDevelopment \
           discord-packaging.json \
           bin/discord-phoenix \
           lib/discord-phoenix/libdiscord_media_core.so \
           lib/discord-phoenix/discord_media \
           lib/discord-phoenix/discord-openh264-helper \
           lib/discord-phoenix/video-codec-probe \
           lib/discord-phoenix/modules/discord_cef-0/discord_cef/libcef.so \
           lib/discord-phoenix/modules/discord_cef-0/discord_cef/discord-phoenix-cef-helper \
           share/doc/discord-phoenix/ThirdPartyNotices.html; do
    [[ -s app/$f ]] || { error "missing or empty payload file: $f"; return 1; }
  done

  # The app resolves its libs relative to the executable, so ldd has to resolve
  # every one of them from the extracted tree against system packages. A "not
  # found" here means depends is wrong.
  local bin
  for bin in app/bin/discord-phoenix \
             app/lib/discord-phoenix/libdiscord_media_core.so \
             app/lib/discord-phoenix/discord_media \
             app/lib/discord-phoenix/video-codec-probe \
             app/lib/discord-phoenix/modules/discord_cef-0/discord_cef/libcef.so \
             app/lib/discord-phoenix/modules/discord_cef-0/discord_cef/discord-phoenix-cef-helper; do
    if ldd "$bin" 2>/dev/null | grep -q 'not found'; then
      error "unresolved shared library in $bin:"
      ldd "$bin" | grep 'not found' >&2
      return 1
    fi
  done
}

package() {
  # Keep the upstream layout under /opt: bin and lib must stay siblings because
  # RUNPATH is $ORIGIN/../lib/discord-phoenix and CEF is found beside the app.
  install -dm755 "$pkgdir/opt/discord-phoenix"
  cp -a app/DiscordDevelopment app/discord-packaging.json app/bin app/lib \
    "$pkgdir/opt/discord-phoenix/"

  # Upstream's own notices are the license for the whole package.
  install -Dm644 app/share/doc/discord-phoenix/ThirdPartyNotices.html \
    "$pkgdir/usr/share/licenses/$pkgname/ThirdPartyNotices.html"

  # The installed command is a wrapper, not the symlink alpha used: it execs
  # the real binary in /opt (so $ORIGIN still resolves) and sets the tuning
  # defaults. Arguments (discord:// URLs, --share-text) pass straight through.
  install -Dm755 discord-phoenix.sh "$pkgdir/usr/bin/discord-phoenix"

  # Named after the app_id (com.discord.libdiscord): Wayland compositors match a
  # running window to its launcher by app_id, not by StartupWMClass.
  install -Dm644 discord-phoenix.desktop \
    "$pkgdir/usr/share/applications/com.discord.libdiscord.desktop"

  # Phoenix no longer ships hicolor icons, so the official PNGs that used to
  # come with the build are kept beside this PKGBUILD.
  local size
  for size in 16 24 32 48 64 128 256 512; do
    install -Dm644 "com.discord.libdiscord-${size}.png" \
      "$pkgdir/usr/share/icons/hicolor/${size}x${size}/apps/com.discord.libdiscord.png"
  done
}
