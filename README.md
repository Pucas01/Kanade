<p align="center">
  <img src="assets/kanade.png" alt="Kanade logo" width="160">
</p>

# Kanade

A native Linux music player for YouTube Music, Spotify and local files.

Other distributions need the equivalent packages: Qt 6.8+, a C++20 compiler, CMake 3.24+, Ninja, Python 3 and Node.js.

## Build

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
python3 -m venv runtime
runtime/bin/pip install -r helper/requirements.txt
build/kanade
```

## Flatpak

```bash
flatpak install flathub org.kde.Platform//6.10 org.kde.Sdk//6.10 org.freedesktop.Sdk.Extension.node22//25.08
flatpak-builder --user --install --force-clean --state-dir=$HOME/.cache/kanade-flatpak/state $HOME/.cache/kanade-flatpak/build flatpak/io.github.Pucas01.Kanade.yml
flatpak run io.github.Pucas01.Kanade
```

## License

[MIT](LICENSE). See [NOTICE](NOTICE) for third-party licenses.
