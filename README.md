# Emergency2013_Patcher

**Emergency 2013 no longer starts on PCs running newer versions of Windows.** So, with a little help from Claude (which basically did all the work), the game is working again... at least on my PC.

Before using the script my game crashes without even opening a window. There seems to be a compatibility issue between modern versions of Windows and the old Vision Engine.

## How to fix the issue

First, navigate to the folder containing the Emergency 2013 executable (`.exe`).

For example:

`D:\Games\Steam\steamapps\common\Emergency2013\bin.x86`


## How to install

1. Navigate to the folder containing the Emergency 2013 executable.

   For example:

   `D:\Games\Steam\steamapps\common\Emergency2013\bin.x86`

2. Download these two files from this repository:
   - `Patch-Emergency.ps1`
   - `EmergencyPatcher.bat`

3. Copy both files into the `bin.x86` folder.

4. Double-click `EmergencyPatcher.bat` to start the patcher.

The batch file automatically detects an available PowerShell installation and launches the PowerShell script, which then patches the game files.

The whole thing is open source, so feel free to check the code yourself. The `.bat` file does nothing more than launch the `.ps1` script.



If everything works correctly, the terminal window should have the following output:

```text
Folder: D:\Games\Steam\steamapps\common\Emergency2013\bin.x86

  Vision90.dll  Start in windowed mode (engine side)       patched
  vBase90.dll   Create the Direct3D device as windowed     patched
  vBase90.dll   Do not change desktop mode on reset        patched
  vBase90.dll   Drop refresh-rate flag (reset code)        patched
  vBase90.dll   Do not change desktop mode at startup      patched
  vBase90.dll   Drop refresh-rate flag (startup, part 1)   patched
  vBase90.dll   Drop refresh-rate flag (startup, part 2)   patched
Saved Vision90.dll  fingerprint 5F60AF3BD423
Saved vBase90.dll  fingerprint 3E64938841C8
```

And that's it! Emergency 2013 should now work again.

## How to undo the changes

If you want to restore the original files just the following command:

```powershell
powershell -ExecutionPolicy Bypass -File .\Patch-Emergency.ps1 -Restore
```

Hopefully, this issue will eventually be fixed officially, making this script unnecessary in the future: But for the while being this is the only option next to using https://sourceforge.net/projects/dxwnd/ that made my game work again.
But with this script DXwnd was not needed anymore.
