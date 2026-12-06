# Emergency2013_Patcher

**Emergency 2013 no longer starts on PCs running newer versions of Windows.** So, with a little help from Claude (which basically did all the work), the game is working again... at least on my PC.

Before using the script my game crashes without even opening a window. There seems to be a compatibility issue between modern versions of Windows and the old Vision Engine.

## How to fix the issue

First, navigate to the folder containing the Emergency 2013 executable (`.exe`).

For example:

`D:\Games\Steam\steamapps\common\Emergency2013\bin.x86`

Once you're in that folder, download the "Patch-Emergency.ps1" and the "EmergencyPatcher.bat" from this git repo and copy it into the Emergency2013\bin.x86 folder.
Then double click on the "EmergencyPatcher.bat" file, and it should automatically open a Powershell Window and patch your game.
The whole script is open source; So you can check yourself that the .bat file is doing nothing other than opening the "Patch-Emergency.ps1" script where you can also look at the code here in the repo.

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
