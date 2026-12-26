# SkyUI SE Community Update (6.0+)

## Building

Use CMake 4.2+, Java and a CMake generator such as Visual Studio 2026, Ninja or Unix Makefiles.
Only the optional 120 FPS patch and the smoke tests require Python 3.

| Preset | Output | Additional requirements |
| --- | --- | --- |
| `swf` | `build/swf/interface/` | None |
| `debug` | Loose files in `MOD_DEBUG_PATH` (defaults to `dist/`) | Skyrim SE, Creation Kit, SKSE64, submodule |
| `release` | `build/release/SkyUI_SE.bsa` and `dist/SkyUI_SE-<version>.zip` | Same as Debug, plus BSArch |

On Windows, run `Build.bat`. On Linux, run `./build.sh`. Both helpers accept a preset name
as their first argument and offer an interactive menu when run without arguments.

### FFDec CLI

The first CMake configure downloads [FFDec CLI 26.6.0 nightly 3776](https://github.com/jindrapetrik/jpexs-decompiler/releases/tag/nightly3776)
and checks its SHA-256 before extraction. All presets reuse `build/tools/FFDec/nightly3776/`
and can run FFDec offline after that.

For an offline first build, place [the original ZIP](https://github.com/jindrapetrik/jpexs-decompiler/releases/download/nightly3776/ffdec_cli_26.6.0_nightly3776.zip)
in `build/tools/FFDec/` and keep its filename. Alternatively, pass `-DFFDEC_CLI=/path/to/ffdec-cli`
to CMake to use an existing launcher and skip the download. Set `-DFFDEC_CLI=` to switch back.

### Working on the interface

Use `Build.bat swf` or `./build.sh swf` to build the interface without installing the game or deploying files.
Alternatively, run the following from the repository root.

```sh
cmake --preset swf
cmake --build --preset swf
```

For faster iteration, build an individual menu with `cmake --build --preset swf --target AS_craftingmenu`.
Target names use the SWF path without the extension, prefixed with `AS_` and with slashes replaced
by underscores. The same targets are available in full builds. To limit parallelism, add `--parallel 4`.

Declare menus and their ActionScript files in [source/swfsources.cmake](source/swfsources.cmake).
Each `add_swf` takes the path relative to `source/swf/` without the XML extension, followed by
optional flags (`DEBUG_ONLY`, `NO_FPS_PATCH`) and class paths relative to `source/actionscript/`.
SWFs without classes are generated directly from XML. For other menus, edits to a class reuse
the compiled XML base and only rerun imports for menus that reference that class.

To enable the 120 FPS patch, configure with `cmake --preset swf -DENABLE_FPS_PATCH=ON`.
Use `OFF` to disable it again. The patcher writes to the build directory and leaves source XML intact.
These options also work with the other presets. FFDec uses `-XX:TieredStopAtLevel=1` for faster
JVM startup. For JVMs without this option, configure with `-DFFDEC_JAVA_OPTIONS=`.

### Full builds

Initialize the Bethesda CMake modules once after cloning.

```sh
git submodule update --init
```

Install the Creation Kit and run it once to unpack the base script sources. Install SKSE64
with its source files, overwriting Creation Kit versions. Use a clean game installation
with no other mods overwriting these files.

| Path under the Skyrim SE installation | Contents |
| --- | --- |
| `Papyrus Compiler/PapyrusCompiler.exe` | Creation Kit compiler |
| `Data/Source/Scripts/` | `TESV_Papyrus_Flags.flg`, `Debug.psc`, `Form.psc`, etc. |
| `Data/Scripts/Source/` | SKSE64 sources including `UI.psc`, `StringUtil.psc`, `SKSE.psc` |

On Linux, install [Proton](https://github.com/ValveSoftware/Proton) and launch Skyrim SE through
Steam once to create the prefix. CMake downloads AFKPexAnon and, for Release, BSArch when needed.

To save local paths, copy [.env.example](.env.example) to `.env` in the repository root.
Use absolute paths to Skyrim SE and, optionally, the MO2 mod folder for Debug deployment.

```dotenv
SkyrimSE_PATH=C:/Program Files (x86)/Steam/steamapps/common/Skyrim Special Edition
MOD_DEBUG_PATH=D:/Mod Organizer 2/mods/SkyUI-dev
```

On Linux, use paths such as `/home/you/.local/share/Steam/steamapps/common/Skyrim Special Edition`.
Paths may contain spaces and optional surrounding quotes. Enter paths literally, without
`$HOME`, `~` or `%LOCALAPPDATA%`. Lines starting with `#` are comments.

`Build.bat`, `build.sh` and `cmake --preset` prefer nonempty environment variables over `.env`.
Leave entries blank to keep Steam detection and interactive prompts in the helpers.
Direct CMake configuration defaults to the standard Steam location and `dist/`.
The `swf` preset needs neither path.

Configure the desired preset once, then rerun the build command after edits.

```sh
cmake --preset debug
cmake --build --preset debug

cmake --preset release
cmake --build --preset release
```

Debug deploys the plugin, compiled scripts, interface files and translations. Reopen a modified
menu in-game to reload its SWF. Release excludes the design-only `gfxfontlib.swf` and packages
`SkyUI_SE.bsa` and `SkyUI_SE.esp` at the root of the ZIP.

### Build tests

Run `python tests/build_smoke.py` from the repository root. The tests use temporary directories
under `build/` to check incremental SWF builds, FPS patching, file deployment and ZIP contents.
They require no Skyrim installation and leave the configured mod folder untouched.

## Contributing

Contributions are welcome! If you'd like to submit a bug fix or add new functionality, please follow these steps:

1. **Fork** the repository and create a new branch from `main`.
2. **Make your changes** — ensure they build successfully using the steps above.
3. **Test** your changes in-game to verify they work as expected.
4. **Open a pull request** against `main` with a clear description of what you changed and why.

### Commit Messages

This project uses [Conventional Commits](https://www.conventionalcommits.org/).

## Credits

- [JPEXS Free Flash Decompiler](https://github.com/jindrapetrik/jpexs-decompiler) by Jindra Petřík — used for ActionScript and XML compilation into SWF files