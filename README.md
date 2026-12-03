# Sung

A native Linux music player for YouTube Music, local files and music servers.

Other distributions need the equivalent packages: Qt 6.8+, a C++20 compiler, CMake 3.24+, Ninja, Python 3 and Node.js.

## Build

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
python3 -m venv runtime
runtime/bin/pip install -r helper/requirements.txt
build/sung
```

## License

[MIT](LICENSE). See [NOTICE](NOTICE) for third-party licenses.
