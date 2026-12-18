# WINE for UG

[简体中文](./README.zh_CN.md)

Run Siemens UG/NX on Linux (Tested: UG/NX 2312).

> The UG/NX 2312 itself is working on wine 11.23-staging, but there is a DrawText line break issue that causes the interface to freeze...


<table>
  <tr>
    <td align="center" valign="middle" width="400">
      <img src="assets/cap1.png"/>
    </td>
    <td align="center" valign="middle" width="400">
      <img src="assets/cap2.png"/>
    </td>
   <td align="center" valign="middle" width="400">
      <img src="assets/cap3.png"/>
    </td>
  </tr>
</table>


## Build

```bash
git submodule update --init --recursive
./scripts/build.sh        # full build (64 + 32 bit)
./scripts/build.sh dll    # build only the patched DLLs (user32, dssenh)
```

Outputs:

- `build/wine`: patched Wine (64 + 32 bit, `all` mode)
- `dist/{x86_64-windows,i386-windows}/{user32,dssenh}.dll`: DLLs with the builtin marker stripped, for use by other Wine instances.


## Usage

### Prerequisites

Install UG/NX on a real machine or VM first. **This project does not include the NX installer and does not guarantee the NX installer runs.**

Requires the VC++ runtime (mfc140 etc.), .NET Framework 4.8 and an SPLM license file.

### System Wine

Wine 11.20+ recommended (this repository is based on 12.0-rc2; tested with Wine 11.23).

1. Initialize the prefix: `WINEPREFIX=/path/to/prefix wineboot -i`
2. Install the VC++ runtime and dotnet48
3. Copy `dist/x86_64-windows/*.dll` to `prefix/drive_c/windows/system32/` and `dist/i386-windows/*.dll` to `syswow64/`.
   These DLLs have the `Wine builtin DLL` marker stripped; otherwise Wine ignores the native override and loads its own builtin DLLs.
4. `WINEPREFIX=/path/to/prefix winecfg`:
   - set the DLL overrides for `user32`, `dssenh` to `native,builtin`
   - set the Windows version to Windows 10
   - map a drive (e.g. `D:`) to the directory containing `Program Files/Siemens/NX2312`

Run:

```bash
export SPLM_LICENSE_SERVER='D:\ProgramData\Siemens\siemens_SSQ.dat'
export UGII_LANG=simpl_chinese
export UGII_BASE_DIR='D:\Program Files\Siemens\NX2312'
export UGII_ROOT_DIR='D:\Program Files\Siemens\NX2312\UGII'
WINEPREFIX=/path/to/prefix wine 'D:\Program Files\Siemens\NX2312\NXBIN\ugraf.exe' -nx
```

### Built Wine (this repo)

Same as above, but no need to copy DLLs or set DLL overrides.

## Disclaimer

This project is not affiliated with Siemens or its affiliates. It does not include or provide the UG/NX installer, license files, or any circumvention material. You must obtain and install UG/NX and its licenses legally, and comply with their license terms.

All patches, scripts, and build artifacts are provided "as is", without warranty of any kind, express or implied, including but not limited to merchantability, fitness for a particular purpose, and non-infringement. Use them at your own risk. The authors are not liable for any data loss, system damage, licensing issues, or other damages arising from the use, inability to use, or misuse of this project.

This project modifies Wine's behavior and is not part of the official Wine project. All trademarks belong to their respective owners. It has been tested only with specific Wine and NX 2312 versions and is not guaranteed to work in other versions, environments, or configurations.

## License

MIT