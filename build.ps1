<#
.SYNOPSIS
Build the native self-hosted MiniLang compiler.

.DESCRIPTION
Uses an existing native compiler when available, otherwise bootstraps from the
sibling Python compiler. Output is staged safely, smoke-tested and then moved
to the requested destination. The object pipeline keeps peak memory bounded.
#>
param(
  [string]$Compiler = "",
  [string]$Output = "",
  [string]$Python = "",
  [switch]$NoReplace,
  [switch]$SkipSmoke,
  [switch]$KeepObjects,
  [switch]$Debug,
  [switch]$BootstrapProbe,
  [switch]$NoBootstrapProbe
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSCommandPath
$script:CompilerIsPython = $false
$script:PythonExe = ""
$script:PythonPrefixArgs = @()
$script:SelectedCompilerExitCode = 1
$script:StageDir = ""

function Resolve-BuildPath {
  # Resolve caller-supplied paths relative to this repository.
  param([string]$Path)
  if ([System.IO.Path]::IsPathRooted($Path)) {
    return [System.IO.Path]::GetFullPath($Path)
  }
  return [System.IO.Path]::GetFullPath((Join-Path $Root $Path))
}

function Test-PathContainedBy {
  # Require a complete child path component; raw StartsWith checks also accept
  # siblings such as "MiniLangCompilerML-backup".
  param(
    [string]$Path,
    [string]$Parent
  )
  $fullPath = [System.IO.Path]::GetFullPath($Path).TrimEnd(
    [System.IO.Path]::DirectorySeparatorChar,
    [System.IO.Path]::AltDirectorySeparatorChar)
  $fullParent = [System.IO.Path]::GetFullPath($Parent).TrimEnd(
    [System.IO.Path]::DirectorySeparatorChar,
    [System.IO.Path]::AltDirectorySeparatorChar)
  if ([string]::Equals($fullPath, $fullParent, [System.StringComparison]::OrdinalIgnoreCase)) {
    return $false
  }
  return $fullPath.StartsWith(
    $fullParent + [System.IO.Path]::DirectorySeparatorChar,
    [System.StringComparison]::OrdinalIgnoreCase)
}

function Resolve-CommandOrFile {
  # Accept either an explicit file or a command discoverable through PATH.
  param(
    [string]$Value,
    [string]$Label
  )
  if (Test-Path -LiteralPath $Value -PathType Leaf) {
    return [System.IO.Path]::GetFullPath($Value)
  }
  $command = Get-Command $Value -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($null -ne $command -and -not [string]::IsNullOrWhiteSpace($command.Path)) {
    return $command.Path
  }
  throw "$Label not found: $Value"
}

function Invoke-SelectedCompiler {
  # Normalize invocation and exit-code capture for native and Python compilers.
  param(
    [string]$CompilerPath,
    [string[]]$Arguments
  )
  if ($script:CompilerIsPython) {
    $prefixArgs = @($script:PythonPrefixArgs)
    & $script:PythonExe @prefixArgs $CompilerPath @Arguments
  } else {
    & $CompilerPath @Arguments
  }
  $script:SelectedCompilerExitCode = [int]$LASTEXITCODE
}

function Remove-CompilerObjects {
  # Remove only the validated object directory associated with one output.
  param([string]$ExePath)
  if ($KeepObjects) { return }
  $objDir = Get-CompilerObjectDir $ExePath
  if ($objDir -and (Test-Path -LiteralPath $objDir)) {
    Remove-Item -LiteralPath $objDir -Recurse -Force
  }
}

function Get-CompilerObjectDir {
  # Only the private stage directory belongs to this invocation. Output-adjacent
  # directories selected by a caller must never become recursive-delete targets.
  param([string]$ExePath)
  $outDir = Split-Path -Parent $ExePath
  $stem = [System.IO.Path]::GetFileNameWithoutExtension($ExePath)
  $objDir = Join-Path (Join-Path $outDir "tmp") $stem
  $full = [System.IO.Path]::GetFullPath($objDir)
  if (-not [string]::IsNullOrWhiteSpace($script:StageDir) -and
      (Test-PathContainedBy $full $script:StageDir)) {
    return $full
  }
  return ""
}

function Invoke-LinkFallback {
  # Reuse completed object emission when only the fresh linker process failed.
  param(
    [string]$CompilerPath,
    [string]$EntryPath,
    [string]$StageExePath
  )

  $objDir = Get-CompilerObjectDir $StageExePath
  if ($objDir -eq "" -or -not (Test-Path -LiteralPath $objDir)) {
    return $false
  }

  $mloCount = @(Get-ChildItem -LiteralPath $objDir -Filter *.mlo -File -ErrorAction SilentlyContinue).Count
  if ($mloCount -le 0) {
    return $false
  }
  $supportObjects = @(Get-ChildItem -LiteralPath $objDir -Filter "*_support.mlo" -File -ErrorAction SilentlyContinue)
  if ($supportObjects.Count -ne 1) {
    return $false
  }

  Write-Host ""
  Write-Host "Retrying link from existing object directory..."
  Write-Host "Object dir: $objDir"
  Write-Host "Objects:    $mloCount"

  $linkArgs = @($EntryPath, $StageExePath, "--link-obj-dir", $objDir, "--subsystem", "console", "--gc-limit", "1536m")
  Invoke-SelectedCompiler -CompilerPath $CompilerPath -Arguments $linkArgs
  $linkExit = $script:SelectedCompilerExitCode
  if ($linkExit -ne 0) {
    throw "Fallback link failed with exit code $linkExit"
  }
  return $true
}

if ($Compiler -eq "") {
  $nativeCompiler = Join-Path $Root "build\mlc_win64.exe"
  $pythonBootstrap = Join-Path (Split-Path -Parent $Root) "MiniLangCompilerPy\mlc_win64.py"
  if ($Debug -and (Test-Path -LiteralPath $pythonBootstrap -PathType Leaf)) {
    $Compiler = $pythonBootstrap
  } elseif (Test-Path -LiteralPath $nativeCompiler -PathType Leaf) {
    $Compiler = $nativeCompiler
  } elseif (Test-Path -LiteralPath $pythonBootstrap -PathType Leaf) {
    $Compiler = $pythonBootstrap
  } else {
    throw "No bootstrap compiler found. Pass -Compiler PATH to a MiniLang compiler executable or to mlc_win64.py."
  }
}
if ($Output -eq "") {
  $Output = if ($Debug) { Join-Path $Root "build\debug\mlc_win64.exe" } else { Join-Path $Root "build\mlc_win64.exe" }
}

$Compiler = Resolve-BuildPath $Compiler
$FinalOutput = Resolve-BuildPath $Output

if (-not (Test-Path -LiteralPath $Compiler)) {
  throw "Compiler not found: $Compiler"
}

$script:CompilerIsPython = [System.IO.Path]::GetExtension($Compiler) -ieq ".py"
if ($Debug -and -not $script:CompilerIsPython) {
  Write-Host "Debug build: using native compiler $Compiler"
}
if ($script:CompilerIsPython) {
  if (-not [string]::IsNullOrWhiteSpace($Python)) {
    $script:PythonExe = Resolve-CommandOrFile $Python "Python interpreter"
    if ([System.IO.Path]::GetFileNameWithoutExtension($script:PythonExe) -ieq "py") {
      $script:PythonPrefixArgs = @("-3")
    }
  } else {
    $pyLauncher = Get-Command "py" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -ne $pyLauncher) {
      $script:PythonExe = $pyLauncher.Path
      $script:PythonPrefixArgs = @("-3")
    } else {
      $script:PythonExe = Resolve-CommandOrFile "python" "Python interpreter"
    }
  }
}

$outDir = Split-Path -Parent $FinalOutput
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($FinalOutput)
$stageToken = ("" + $PID + "." + [System.Guid]::NewGuid().ToString("N"))
$stageDir = Join-Path ([System.IO.Path]::GetTempPath()) ("mlc_build_" + $stageToken)
$script:StageDir = $stageDir
$stageOutput = Join-Path $stageDir ($baseName + ".next.exe")
$stagePdb = [System.IO.Path]::ChangeExtension($stageOutput, ".pdb")
$replaceFinal = -not $NoReplace
if ($NoReplace) {
  if ([string]::Equals($FinalOutput, $Compiler, [System.StringComparison]::OrdinalIgnoreCase)) {
    $FinalOutput = Join-Path $outDir ($baseName + ".next.exe")
  }
}
$finalPdb = [System.IO.Path]::ChangeExtension($FinalOutput, ".pdb")
New-Item -ItemType Directory -Force -Path $stageDir | Out-Null

$smokeTimer = $null
try {
  if (Test-Path -LiteralPath $stageOutput) {
    Remove-Item -LiteralPath $stageOutput -Force
  }

$entry = Join-Path $Root "mlc_win64.ml"
$gcLimit = if ($Debug -and -not $script:CompilerIsPython) { "3072m" } else { "1536m" }
$buildArgs = @(
  $entry,
  $stageOutput,
  "-I", $Root,
  # Reserving address space is cheap on x64. The larger compiler heap lets the
  # resulting compiler handle very large monolithic targets such as MiniQuake;
  # committed memory starts at 512 MiB, grows on demand and can be trimmed to
  # 16 MiB after GC. This keeps the waiting object-pipeline coordinator small
  # without adding commit churn to the allocation-heavy emitter startup.
  "--heap-reserve", "8g",
  "--heap-commit", "512m",
  "--heap-shrink",
  "--heap-shrink-min", "16m",
  "--gc-limit", $gcLimit
)
if ($Debug) {
  $buildArgs += "--debug-info"
  $buildArgs += "--pdb"
  $buildArgs += "--pdb-reference"
  $buildArgs += $finalPdb
} else {
  $buildArgs += "--object-pipeline"
}
# Diagnostics must be opt-in: heap/label probing materially perturbs timings.
# Preserve the old negative switch; it wins if both switches are supplied.
$enableBootstrapProbe = $BootstrapProbe -and -not $NoBootstrapProbe -and -not $script:CompilerIsPython
if ($enableBootstrapProbe) {
  $buildArgs += "--mem-probe"
}

Write-Host "Compiler: $Compiler"
Write-Host "Entry:    $entry"
Write-Host "Stage:    $stageOutput"
if ($replaceFinal) {
  Write-Host "Output:   $FinalOutput"
} else {
  Write-Host "Output:   $FinalOutput"
}
if ($enableBootstrapProbe) {
  Write-Host "Bootstrap: mem-probe enabled"
} elseif ($BootstrapProbe -and $script:CompilerIsPython) {
  Write-Host "Bootstrap: mem-probe omitted for Python compiler"
}

$buildTimer = [System.Diagnostics.Stopwatch]::StartNew()
Invoke-SelectedCompiler -CompilerPath $Compiler -Arguments $buildArgs 2>&1 | ForEach-Object {
  $line = "" + $_
  if ($line -notmatch '^\[mem\]') {
    Write-Host $line
  }
}
$buildExit = $script:SelectedCompilerExitCode

if ($buildExit -ne 0) {
  $linked = Invoke-LinkFallback $Compiler $entry $stageOutput
  if (-not $linked) {
    throw "Compiler build failed with exit code $buildExit"
  }
}
$buildTimer.Stop()
if (-not (Test-Path -LiteralPath $stageOutput)) {
  throw "Compiler build did not produce output: $stageOutput"
}
if ($Debug -and -not (Test-Path -LiteralPath $stagePdb)) {
  throw "Compiler build did not produce PDB: $stagePdb"
}

if (-not $SkipSmoke) {
  $smokeSrc = Join-Path $stageDir "smoke.ml"
  $smokeExe = Join-Path $stageDir "smoke.exe"
  Set-Content -LiteralPath $smokeSrc -Encoding ASCII -Value @(
    'print "hello"',
    'x = 1',
    'print "x=" + x'
  )
  if (Test-Path -LiteralPath $smokeExe) {
    Remove-Item -LiteralPath $smokeExe -Force
  }

  $smokeTimer = [System.Diagnostics.Stopwatch]::StartNew()
  & $stageOutput $smokeSrc $smokeExe "--heap-reserve" "4g" "--heap-commit" "256m" "--gc-limit" "128m"
  $smokeCompileExit = $LASTEXITCODE
  if ($smokeCompileExit -ne 0) {
    throw "Smoke compile failed with exit code $smokeCompileExit"
  }
  & $smokeExe
  $smokeRunExit = $LASTEXITCODE
  $smokeTimer.Stop()
  if ($smokeRunExit -ne 0) {
    throw "Smoke executable failed with exit code $smokeRunExit"
  }

  Remove-CompilerObjects $smokeExe
  Remove-Item -LiteralPath $smokeSrc -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $smokeExe -Force -ErrorAction SilentlyContinue
}

  # Keep the executable and its PDB from the same build. Both previous files
  # remain available until the new pair has been published successfully.
  $backupExe = Join-Path $stageDir "previous.exe"
  $backupPdb = Join-Path $stageDir "previous.pdb"
  $publishedExe = $false
  try {
    if (Test-Path -LiteralPath $FinalOutput) {
      Move-Item -LiteralPath $FinalOutput -Destination $backupExe -Force
    }
    if ($Debug -and (Test-Path -LiteralPath $finalPdb)) {
      Move-Item -LiteralPath $finalPdb -Destination $backupPdb -Force
    }
    Move-Item -LiteralPath $stageOutput -Destination $FinalOutput -Force
    $publishedExe = $true
    if ($Debug) {
      Move-Item -LiteralPath $stagePdb -Destination $finalPdb -Force
    }
  } catch {
    if ($publishedExe) {
      Remove-Item -LiteralPath $FinalOutput -Force -ErrorAction SilentlyContinue
    }
    if (Test-Path -LiteralPath $backupExe) {
      Move-Item -LiteralPath $backupExe -Destination $FinalOutput -Force
    }
    if ($Debug -and (Test-Path -LiteralPath $backupPdb)) {
      Remove-Item -LiteralPath $finalPdb -Force -ErrorAction SilentlyContinue
      Move-Item -LiteralPath $backupPdb -Destination $finalPdb -Force
    }
    throw
  }

  Remove-CompilerObjects $stageOutput
} finally {
  # The GUID-named stage is owned exclusively by this invocation. Clean it on
  # compile, smoke, publication and success paths alike unless the caller
  # explicitly requested the retained MLO files for investigation.
  if (-not $KeepObjects -and (Test-Path -LiteralPath $stageDir)) {
    Remove-Item -LiteralPath $stageDir -Recurse -Force -ErrorAction SilentlyContinue
  }
}

Write-Host ""
Write-Host ("Build complete in {0:n3}s." -f $buildTimer.Elapsed.TotalSeconds)
if (-not $SkipSmoke) {
  Write-Host ("Smoke test complete in {0:n3}s." -f $smokeTimer.Elapsed.TotalSeconds)
}
if ($replaceFinal) {
  Write-Host "Wrote: $FinalOutput"
} else {
  Write-Host "Wrote: $FinalOutput"
}
