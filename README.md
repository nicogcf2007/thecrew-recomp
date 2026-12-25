# The Crew recompiled for PC

**The Crew (2014, Xbox 360)** running on Windows without an emulator and without Ubisoft's servers. The game's PowerPC
code is translated to C++ once, on your PC, with the [ReXGlue SDK](https://github.com/rexglue/rexglue-sdk), and compiled
as a normal program.

*[Español más abajo](#español)*

**This repository has no game files and no translated game code.** You need your own copy of the game (both discs) and
you build the program yourself. Unofficial fan project, not affiliated with Ubisoft or Microsoft.

## Status

It works, with the [offline patches](https://github.com/nicogcf2007/thecrew-offline-360) already inside the executable:

- Title, menu, load (20-30 s), missions, free roam, sound, Xbox pad, saving and loading.
- 16 minutes of continuous automatic driving without a hang, and a long session by a person who finished a race.
- The save is the same file Xenia uses; it opens in both.

Speed depends on your graphics card. On the only PC we have, a laptop with integrated Intel UHD graphics, it runs at
8-11 FPS with the GPU at ~98 %. The translated code is not the limit there: with drawing turned off
(`--gpu.driver=null`) the same scene stays at the game's 30 FPS cap. **We have not tried it with a dedicated GPU.**

The patches also touch two things that are not about the servers' answers: the interior camera no longer shakes, and the Uplay entry
of the player panel does nothing instead of starting another program. The second one is new and has only been seen in the PC build of the
[Switch port](https://github.com/nicogcf2007/thecrew-nx), not in this one.

Known problems: fine lines on the car body (they are also in Xenia); one report of textures reloading for a second with
the nitro, not reproduced.

## Build

You need Windows x64, Visual Studio (C++ tools and Windows SDK), LLVM/Clang, CMake 3.25+, Ninja, Python 3.11+ with
`pycryptodome`, and the [ReXGlue SDK 0.15.0](https://github.com/rexglue/rexglue-sdk/releases) for win-amd64. We used
Clang 22.1.8, CMake 4.5.2 and Ninja 1.13.2. Run everything from the root of the repository, in the *x64 Native Tools*
prompt.

1. Put your discs in `juego\` as `The Crew (Disc 1).iso` and `The Crew (Disc 2).iso`, and unpack the ReXGlue SDK in
   `rexglue\sdk\win-amd64` (or set `REXGLUE_SDK` to its folder).
2. Take the executable out of disc 2 and apply the offline patches. `xex.py` needs the retail XEX key in
   `XEX2_RETAIL_KEY`; it is not included.
   ```
   python herramientas/xiso.py extrae "juego/The Crew (Disc 2).iso" juego/disco2 default.xex
   python herramientas/xex.py bloque juego/disco2/default.xex juego/disco2/juego
   python herramientas/xex_parcheado.py juego/disco2/default.xex juego/disco2/juego.bin "xenia/patches/555308CB - The Crew.patch.toml" pc/assets/default.xex
   ```
3. Install the 5 data packages (about 8 GB):
   ```
   python herramientas/instala.py pc/usuario
   ```
4. Translate and compile. The translation takes under a minute and writes 421 MB of C++; compiling it takes much longer.
   ```
   powershell -ExecutionPolicy Bypass -File pc/compila.ps1
   ```
5. Play:
   ```
   powershell -ExecutionPolicy Bypass -File pc/lanza.ps1
   ```
   On *Press any button* press Start. The save is in `pc\usuario\partida\cache\The Crew\1.gameSave`.

The executable built this way loads an existing save. We have only started it with one, made in Xenia with the
[offline patches](https://github.com/nicogcf2007/thecrew-offline-360); a first start without a save is untested. To
begin a new career, generate the patch file without `cargar` before step 2:

```
python herramientas/parches.py 687909AFEA2A0C75 offline exito mision recompensas respuestas compra
```

These steps are the ones we used, put in order; nobody has repeated them from a clean copy yet. If one fails, open an
issue.

Keyboard: `E` accelerate, `Q` brake, `A`/`D` steer, arrows camera, Space = A, Backspace = B, `L` = X, `P` = Y,
`X` = Start, `Z` = Back. An Xbox pad works if it is connected before opening the game.

## What is here

| Path | What it is |
|---|---|
| `pc/src/main.cpp` | The program. Mounts a real folder for `cache:`, where the game saves |
| `pc/src/thecrew_hooks.cpp` | Two hooks used by automatic tests: a virtual pad and a frame counter |
| `pc/config/arreglos.toml` | Tells the translator about the routines the offline patches add |
| `herramientas/` | Disc, package and executable tools, shared with the offline patches |

Findings that may help other projects:

- The translator had no analysis errors with the original code. ReXGlue 0.15 does not translate `ldbrx`/`stdbrx`; here
  they come in 33 read-write pairs that only copy data, so `xex_parcheado.py` replaces them with `ldx`/`stdx`.
- The game links `cache:` to `\Device\cache1` (or `cache0`) and nothing is mounted there by default.
- ReXGlue expects 328-byte content headers (`XCONTENT_AGGREGATE_DATA`). With the longer STFS header Xenia keeps for one of
  the packages, the game crashes a few seconds after starting.

## Related

- [thecrew-offline-360](https://github.com/nicogcf2007/thecrew-offline-360): the offline patches, for Xenia.
- [thecrew-nx](https://github.com/nicogcf2007/thecrew-nx): the port to Nintendo Switch.

## License

MIT, see [LICENSE](LICENSE). The CMake files come from ReXGlue's project template. ReXGlue is built on the
[Xenia](https://xenia.jp) project. The Crew is a trademark of Ubisoft Entertainment.

---

## Español

**The Crew (2014, Xbox 360)** en Windows, sin emulador y sin los servidores de Ubisoft. El código del juego se convierte
a C++ en tu PC con ReXGlue y se compila como un programa normal. **Aquí no hay archivos del juego ni código
convertido**: hace falta tu propia copia (los dos discos) y compilarlo tú.

**Funciona:** menú, misiones, conducción libre, sonido, mando de Xbox, guardar y continuar. En nuestro único PC, un
portátil con gráfica integrada, va a 8-11 FPS y el límite es la gráfica: sin dibujar se mantiene en los 30 FPS del juego.
Con una gráfica dedicada no lo hemos probado.

Los pasos para compilar están arriba, en [Build](#build). Son los que usamos nosotros, puestos en orden; nadie los ha
repetido todavía desde cero. Si alguno falla, abre un *issue*.
