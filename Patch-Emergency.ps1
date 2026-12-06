<#
 Emergency 2013 / 2014 - startup fix
 Fixes: "Could not set screen mode (error:-2)" and crashes after the videos.

 HOW TO USE
   1. Close the game.
   2. Open PowerShell in the game's "bin.x86" folder (the one with em2013.exe).
   3. Run:   powershell -ExecutionPolicy Bypass -File .\Patch-Emergency.ps1
      Every line should say "patched". Then start the game.
   To undo:  powershell -ExecutionPolicy Bypass -File .\Patch-Emergency.ps1 -Restore
   From another folder, add:  -GameDir "D:\...\Emergency2013\bin.x86"

 Only Vision90.dll and vBase90.dll are changed, and copies of the originals are saved
 as *.orig first. Nothing is downloaded. Read the code below if you want to check.
#>
param(
    [string]$GameDir = ".",
    [switch]$Restore
)

# If anything goes wrong, stop right away instead of carrying on.
$ErrorActionPreference = "Stop"

# The folder that holds Vision90.dll and vBase90.dll (the game's bin.x86 folder).
# By default it is the folder you are standing in.
$GameFolder = (Resolve-Path $GameDir).Path

# "restore" = put the original files back, "" = apply the patch.
$Mode = ""
if ($Restore) { $Mode = "restore" }

# The two engine files we change.
$FileNames = @("Vision90.dll", "vBase90.dll")

# ----------------------------------------------------------------------------
#  THE PATCH LIST
#
#  Each patch says: "find these bytes in this file and change them to those".
#  Bytes are written in hex. "??" means "any byte" - used for numbers that are
#  different in every build of the DLL. That makes the patch work on more than
#  one build, and refuse to touch anything it does not recognise.
#
#    File     - which DLL to patch
#    What     - a plain-English description (only used for the screen output)
#    Expected - how many places in the file must match (a safety check)
#    Old      - the bytes we look for
#    New      - the bytes we write instead ("??" = leave that byte alone)
# ----------------------------------------------------------------------------
$Patches = @(
    @{
        File     = "Vision90.dll"
        What     = "Start in windowed mode (engine side)"
        Expected = 1
        Old      = "80 7d 3d 00 74 07 68 ?? ?? ?? ?? eb 05 68"
        New      = "c6 45 3d 00 eb 07 68 ?? ?? ?? ?? eb 05 68"
    },
    @{
        File     = "vBase90.dll"
        What     = "Create the Direct3D device as windowed"
        Expected = 1
        Old      = "33 c9 89 57 1c 38 5e 3d 0f 94 c1 89 4f 20"
        New      = "33 c9 89 57 1c b1 01 90 90 90 90 89 4f 20"
    },
    @{
        File     = "vBase90.dll"
        What     = "Do not change desktop mode on reset"
        Expected = 1
        Old      = "80 7e 3d 00 0f 84 ?? ?? ?? ?? 8b 4e 34"
        New      = "31 c0 90 90 0f 84 ?? ?? ?? ?? 8b 4e 34"
    },
    @{
        File     = "vBase90.dll"
        What     = "Drop refresh-rate flag (reset code)"
        Expected = 1
        Old      = "c7 44 24 5c 00 00 58 00 89 44 24 60"
        New      = "c7 44 24 5c 00 00 18 00 89 44 24 60"
    },
    @{
        File     = "vBase90.dll"
        What     = "Do not change desktop mode at startup"
        Expected = 2
        Old      = "80 7b 3d 00 0f 84 ?? 00 00 00 8b 53 34 52"
        New      = "31 c9 90 90 0f 84 ?? 00 00 00 8b 53 34 52"
    },
    @{
        File     = "vBase90.dll"
        What     = "Drop refresh-rate flag (startup, part 1)"
        Expected = 1
        Old      = "c7 44 24 4c 20 00 5c 00 e8"
        New      = "c7 44 24 4c 20 00 1c 00 e8"
    },
    @{
        File     = "vBase90.dll"
        What     = "Drop refresh-rate flag (startup, part 2)"
        Expected = 1
        Old      = "c7 84 24 84 00 00 00 20 00 5c 00 e8"
        New      = "c7 84 24 84 00 00 00 20 00 1c 00 e8"
    }
)

# ----------------------------------------------------------------------------
#  HELPER 1: turn hex text such as "80 7d ?? 00" into a list of numbers.
#  "??" becomes -1, which we treat as "matches anything".
# ----------------------------------------------------------------------------
function Convert-HexText($text) {
    $numbers = @()
    foreach ($piece in $text.Split(" ")) {
        if ($piece -eq "") { continue }
        if ($piece -eq "??") {
            $numbers += -1
        } else {
            $numbers += [Convert]::ToInt32($piece, 16)
        }
    }
    return $numbers
}

# ----------------------------------------------------------------------------
#  HELPER 2: find every place in the file where the pattern matches.
#  Returns a list of positions (0 = the very first byte of the file).
# ----------------------------------------------------------------------------
function Find-Pattern($bytes, $pattern) {
    $found = @()
    $firstByte = [byte]$pattern[0]

    # [Array]::IndexOf jumps straight to the next byte equal to the first byte
    # of the pattern. That is much faster than checking every position by hand.
    $start = [Array]::IndexOf($bytes, $firstByte, 0)
    while ($start -ge 0) {

        # Only check if the whole pattern fits before the end of the file.
        if ($start + $pattern.Length -le $bytes.Length) {
            $allMatch = $true
            for ($i = 1; $i -lt $pattern.Length; $i++) {
                $wanted = $pattern[$i]
                # -1 means "any byte is fine" so only compare real values.
                if ($wanted -ge 0 -and $bytes[$start + $i] -ne $wanted) {
                    $allMatch = $false
                    break
                }
            }
            if ($allMatch) { $found += $start }
        }

        $start = [Array]::IndexOf($bytes, $firstByte, $start + 1)
    }
    return $found
}

# ----------------------------------------------------------------------------
#  HELPER 3: apply one patch to the file contents held in memory.
#  Returns "patched", "already patched" or "NOT FOUND".
# ----------------------------------------------------------------------------
function Apply-OnePatch($bytes, $patch) {
    $oldPattern = @(Convert-HexText $patch.Old)
    $newPattern = @(Convert-HexText $patch.New)

    # Look for the original bytes.
    $places = @(Find-Pattern $bytes $oldPattern)
    if ($places.Count -eq $patch.Expected) {
        # Found exactly where we expected: write the new bytes over them.
        foreach ($place in $places) {
            for ($i = 0; $i -lt $newPattern.Length; $i++) {
                if ($newPattern[$i] -ge 0) {
                    $bytes[$place + $i] = [byte]$newPattern[$i]
                }
            }
        }
        return "patched"
    }

    # Not found - maybe the patch was already applied on an earlier run.
    $alreadyPlaces = @(Find-Pattern $bytes $newPattern)
    if ($alreadyPlaces.Count -eq $patch.Expected) {
        return "already patched"
    }

    # Neither: this is a different build of the DLL. Do not touch it.
    return "NOT FOUND"
}

# ============================================================================
#  MAIN PROGRAM
# ============================================================================
try {
    Write-Host ""
    Write-Host "Folder: $GameFolder"
    Write-Host ""

    # ---- Undo mode: copy the saved originals back -------------------------
    if ($Mode -eq "restore") {
        foreach ($name in $FileNames) {
            $path   = Join-Path $GameFolder $name
            $backup = $path + ".orig"
            if (Test-Path $backup) {
                Copy-Item $backup $path -Force
                Write-Host "Restored $name"
            } else {
                Write-Host "No backup found for $name (looked for $name.orig)"
            }
        }
        return
    }

    # ---- Step 1: read both DLLs into memory --------------------------------
    $fileData = @{}      # name -> the file's bytes
    $changed  = @{}      # name -> did we change anything in it?
    foreach ($name in $FileNames) {
        $path = Join-Path $GameFolder $name
        if (-not (Test-Path $path)) {
            throw "Cannot find $name. Put this file in the game's bin.x86 folder."
        }
        $fileData[$name] = [IO.File]::ReadAllBytes($path)
        $changed[$name]  = $false
    }

    # ---- Step 2: try every patch (in memory only - nothing saved yet) ------
    $problem = $false
    foreach ($patch in $Patches) {
        $result = Apply-OnePatch $fileData[$patch.File] $patch
        Write-Host ("  {0,-13} {1,-42} {2}" -f $patch.File, $patch.What, $result)

        if ($result -eq "patched")   { $changed[$patch.File] = $true }
        if ($result -eq "NOT FOUND") { $problem = $true }
    }

    # ---- Step 3: if anything was not recognised, stop WITHOUT saving -------
    if ($problem) {
        Write-Host ""
        Write-Host "Nothing was changed: this version of the engine files is not recognised."
        Write-Host "If you want to report it, include these fingerprints:"
        foreach ($name in $FileNames) {
            $hash = (Get-FileHash (Join-Path $GameFolder $name)).Hash
            Write-Host ("  {0}  {1}" -f $name, $hash.Substring(0, 12))
        }
        return
    }

    # ---- Step 4: save the changed files (and keep a backup of the original)
    foreach ($name in $FileNames) {
        if ($changed[$name]) {
            $path   = Join-Path $GameFolder $name
            $backup = $path + ".orig"
            if (-not (Test-Path $backup)) {
                Copy-Item $path $backup          # keep the untouched original
            }
            [IO.File]::WriteAllBytes($path, $fileData[$name])
            $hash = (Get-FileHash $path).Hash
            Write-Host ("Saved {0}  fingerprint {1}" -f $name, $hash.Substring(0, 12))
        }
    }

    Write-Host ""
    Write-Host "Done. You can start the game now."
    Write-Host "If a Steam update or 'Verify integrity' brings the old files back, run this again."
}
catch {
    # Show a readable error message instead of a wall of red text.
    Write-Host ""
    Write-Host "Something went wrong: $($_.Exception.Message)"
}
