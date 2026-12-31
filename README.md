# ETS2 on Intel Arc B580 · DXVK T9

An unofficial patch for [DXVK v3.2.1](https://github.com/doitsujin/dxvk/tree/v3.2.1) on Windows x64. It addresses two buffer allocation crashes observed in Euro Truck Simulator 2, first at startup and then when entering the truck.

**Tested by Hetisen on one Arc B580.** The T9 build reached driving and exited normally in a short test. Long sessions and other GPU or driver combinations remain unverified. This repository distributes the patch and build script only.

## Build and install

1. Download this repository as a ZIP and extract it to a short path such as `C:\ETS2-T9`. Open an updated MSYS2 UCRT64 terminal.
2. Run the commands below. The script uses pacman to install build dependencies, fetches DXVK and its submodules, applies the patch and verifies the patched source before compiling.

```bash
cd /c/ETS2-T9
bash compilar.sh
```

3. Find `d3d11.dll`, `dxgi.dll` and `SHA256SUMS` in the printed `build-*/x64` folder.
4. Close ETS2. Back up any existing DLLs with those names outside the game directory. Copy both new DLLs next to `eurotrucks2.exe` in `bin/win_x64`.
5. Launch in DirectX 11 mode, enter the truck and check `eurotrucks2_d3d11.log` for allocation errors. To revert, close the game, remove the two installed DLLs and restore any backups.

## What changed

The failing 16-byte buffer used `0x2002f`. Its allowed memory types were 0 and 4, while the requested host-visible, coherent, cached properties selected type 3. The masks had no overlap.

T9 tries the original allocation first. For eligible global buffers, it can retry on type 4 if the normal mask has no overlap and all requested usage bits are supported. It retains host visibility and coherence. For cached requests, it first checks that no allowed type satisfies the full cached request. CPU reads may be slower without caching.

**Scope:** The fallback assumes the observed memory type layout. It does not check the GPU model or executable. Use this build only for the tested setup. Standard DXVK logging remains enabled.

## Credits

Investigation, builds and hardware testing by **Hetisen**. ChatGPT assisted with code and analysis. Based on DXVK by Philip Rebohle and contributors. See [LICENSE](LICENSE) for the original zlib notice. This modification is independent of the DXVK project.


## Dependency credits

Thanks to the maintainers and contributors of the [DXVK v3.2.1 submodules](https://github.com/doitsujin/dxvk/blob/v3.2.1/.gitmodules) fetched by the build script.

- [dxbc-spirv](https://github.com/doitsujin/dxbc-spirv) translates Direct3D shader bytecode to SPIR-V.
- [libdisplay-info](https://github.com/doitsujin/libdisplay-info/tree/dxvk) parses display information.
- Khronos provides [Vulkan-Headers](https://github.com/KhronosGroup/Vulkan-Headers) and [SPIRV-Headers](https://github.com/KhronosGroup/SPIRV-Headers). The source tree also includes Joshua Ashton’s [mingw-directx-headers](https://github.com/Joshua-Ashton/mingw-directx-headers) for native builds.

The Windows build uses [MSYS2 UCRT64](https://www.msys2.org/), [Git](https://git-scm.com/), [MinGW-w64](https://www.mingw-w64.org/), [GCC](https://gcc.gnu.org/), [GNU Binutils](https://www.gnu.org/software/binutils/), [Meson](https://mesonbuild.com/), [Ninja](https://ninja-build.org/), [glslang](https://github.com/KhronosGroup/glslang) and [pkgconf](https://github.com/pkgconf/pkgconf).

Each project has its own license. See the linked projects for details.
