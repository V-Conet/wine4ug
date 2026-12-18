# WINE for UG

[English](./README.md)

在 Linux 上运行 Siemens UG/NX （Tested: UG/NX 2312）。

> UG/NX 2312 本体已可在 wine 11.23-staging 上运行，单会有 DrawText 断行问题导致界面卡死...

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


## 构建

```bash
git submodule update --init --recursive
./scripts/build.sh        # 全部构建（64 + 32 位）
./scripts/build.sh dll    # 只构建补丁涉及的 DLL（user32、dssenh）
```

产物：

- `build/wine`：打好补丁的 Wine（64 + 32 位，`all` 模式）
- `dist/{x86_64-windows,i386-windows}/{user32,dssenh}.dll`：已去除 builtin 标记的 DLL，供其他 Wine 使用


## 使用

### 前提

请先在实体机或虚拟机完成 UG/NX 安装。**本项目不包含安装程序，也不保证安装程序可运行。**

需要 VC++ 运行库（mfc140 等）、.NET Framework 4.8 和 SPLM 许可文件。
首次启动若弹出“产品创优计划”对话框，选择拒绝/关闭即可。

### 系统 Wine

建议 Wine 11.20+（本仓库基于 12.0-rc2，Wine 11.23 实测可用）。

1. 创建 Prefix ：`WINEPREFIX=/path/to/prefix wineboot -i`
2. 安装 VC++ 运行库和 dotnet48
3. 把 `dist/x86_64-windows/*.dll` 复制到 `prefix/drive_c/windows/system32/`，`dist/i386-windows/*.dll` 复制到 `syswow64/`
   （这些 DLL 已去除 `Wine builtin DLL` 标记；否则即使设置了 native 覆盖，Wine 仍会加载自带 builtin）
4. `WINEPREFIX=/path/to/prefix winecfg`：
   - 将 `user32`、`dssenh` 的 DLL 覆盖设为 `native,builtin`
   - Windows 版本设为 Windows 10
   - 添加磁盘映射，例如 `D:` 指向包含 `Program Files/Siemens/NX2312` 的目录

运行：

```bash
export SPLM_LICENSE_SERVER='D:\ProgramData\Siemens\siemens_SSQ.dat'
export UGII_LANG=simpl_chinese
export UGII_BASE_DIR='D:\Program Files\Siemens\NX2312'
export UGII_ROOT_DIR='D:\Program Files\Siemens\NX2312\UGII'
WINEPREFIX=/path/to/prefix wine 'D:\Program Files\Siemens\NX2312\NXBIN\ugraf.exe' -nx
```

### 使用构建的 Wine

同上，但不再需要复制 DLL、设置 DLL override

## 免责声明

本项目与 Siemens 及其关联公司无关，也不包含、不提供 UG/NX 安装程序、许可文件或任何破解内容。使用本项目前，请自行通过合法途径获取并安装 UG/NX 及相应许可，并遵守其许可协议。

本项目提供的补丁、脚本和编译产物均按“现状”提供，不附带任何明示或暗示的担保，包括但不限于适销性、特定用途适用性及不侵权。使用本项目的风险由使用者自行承担；因使用、无法使用或误用本项目而导致的任何数据丢失、系统损坏、许可问题或其他损失，作者不承担责任。

本项目修改的是 Wine 的行为，并非 Wine 官方项目的一部分；涉及的商标归各自所有者所有。已在特定版本的 Wine 与 NX 2312 上测试，但不保证在其他版本、环境或配置下可用。

## License

MIT