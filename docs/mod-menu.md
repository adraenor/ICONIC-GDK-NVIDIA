# Story-mode mod menu

Press **F4** in story mode to open or close the ScriptHook VI trainer. Use the arrow keys to navigate, Enter to select and Backspace to go back. F1 opens ICONIC's graphics settings and F3 shows its performance panel.

The trainer supports the Xbox Series build 1.0.2.1 on Windows x64. Its player, vehicle, teleport, time and weather pages show which functions the running build supports. Some actions are experimental or unavailable. The trainer includes an offline guard. [Trainer features and limitations](https://github.com/modpapi/scripthook-vi/blob/57b1946d1a72ef055766ac76f2145151ee53feb6/docs/TRAINER.md)

## Install and enable

Install Git, CMake 3.24 or newer, and Visual Studio 2022 with the Desktop development with C++ workload. Run the installer from this checkout and substitute your own game folder.

```powershell
.\scripts\Install-ModMenu.ps1 -GameDir 'D:\Games\GTA VI'
$env:ICONIC_MOD_MENU = '1'
.\PLAY_FRAMEGEN.cmd
```

The installer builds a pinned revision of ScriptHook VI, runs its trainer tests, and places the core, trainer and per-build native table in the game's `shvi` directory. An existing `shvi` directory is preserved. In a launcher profile, set `ICONIC_MOD_MENU=1` for play. Remove the setting or set it to `0` to play without the trainer.

If F4 does not open the menu, check `shvi\shvi.log` in the game folder for the overlay, plugin load and game-ready messages. The trainer starts when the game's script thread is ready. [ScriptHook VI and its VIctory host interface](https://github.com/modpapi/scripthook-vi/tree/57b1946d1a72ef055766ac76f2145151ee53feb6)
