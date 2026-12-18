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