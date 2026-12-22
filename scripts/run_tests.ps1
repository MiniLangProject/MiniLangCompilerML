<#
Compile and run the self-hosted compiler regression suite.

The runner validates the compiler CLI, compiled MiniLang harness, ABI/input
regressions, assembly listings and focused historical reproductions.
#>
param(
  [string]$Compiler = "",
  [string[]]$CompilerArgs = @(),
  [switch]$NoDefaultCompilerArgs,
  [switch]$SkipRunnerBuild,
  [switch]$SkipRepros,
  [switch]$KeepArtifacts,
  [switch]$ShowCompilerProgress,
  [string]$LogPath = "",
  [string]$ArtifactsDir = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $PSCommandPath
$Root = Split-Path -Parent $ScriptDir
$script:ArtifactsBaseDir = ""
$script:ArtifactOwnerToken = ""
$script:ArtifactOwnerMarker = ""

function Resolve-RepoPath {
  param([string]$Path)
  if ([System.IO.Path]::IsPathRooted($Path)) {
    return [System.IO.Path]::GetFullPath($Path)
  }
  return [System.IO.Path]::GetFullPath((Join-Path $Root $Path))
}

function Quote-Arg {
  param([string]$Value)
  if ($null -eq $Value) { return '""' }
  if ($Value -match '[\s"]') {
    return '"' + ($Value -replace '"', '\"') + '"'
  }
  return $Value
}

function Format-Command {
  param(
    [string]$FilePath,
    [string[]]$Arguments
  )
  $parts = @((Quote-Arg $FilePath))
  foreach ($arg in $Arguments) {
    $parts += (Quote-Arg $arg)
  }
  return ($parts -join " ")
}

function Write-LogLine {
  param([string]$Line)
  Add-Content -LiteralPath $script:ResolvedLogPath -Encoding UTF8 -Value $Line
}

function Should-Print-Line {
  param([string]$Line)
  if ($ShowCompilerProgress) { return $true }
  if ($Line -match '^\[(phase|obj|link)\]') { return $false }
  return $true
}

function Invoke-NativeStep {
  param(
    [string]$Name,
    [string]$FilePath,
    [string[]]$Arguments
  )

  Write-Host ""
  Write-Host "== $Name =="
  Write-Host ("> " + (Format-Command $FilePath $Arguments))
  Write-LogLine ""
  Write-LogLine "== $Name =="
  Write-LogLine ("> " + (Format-Command $FilePath $Arguments))

  $timer = [System.Diagnostics.Stopwatch]::StartNew()
  # Fixtures such as process_spawn write to stderr on purpose. PowerShell turns
  # that into an ErrorRecord, which the script-wide Stop preference would
  # escalate to a terminating error and abort the whole run.
  $ErrorActionPreference = "Continue"
  & $FilePath @Arguments 2>&1 | ForEach-Object {
    $line = "" + $_
    Write-LogLine $line
    if (Should-Print-Line $line) {
      Write-Host $line
    }
  }
  $exitCode = $LASTEXITCODE
  $timer.Stop()

  $summary = ("{0}: exit={1} time={2:n3}s" -f $Name, $exitCode, $timer.Elapsed.TotalSeconds)
  Write-Host $summary
  Write-LogLine $summary

  return [pscustomobject]@{
    Name = $Name
    ExitCode = $exitCode
    Seconds = $timer.Elapsed.TotalSeconds
  }
}

function Test-PathContainedBy {
  # Compare complete path components instead of accepting sibling names that
  # merely share a textual prefix with the intended parent directory.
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
  $prefix = $fullParent + [System.IO.Path]::DirectorySeparatorChar
  return $fullPath.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)
}

function Invoke-CompilerVersionCheck {
  param(
    [string]$Name,
    [string]$CompilerPath
  )

  Write-Host ""
  Write-Host "== $Name =="
  Write-LogLine ""
  Write-LogLine "== $Name =="
  $timer = [System.Diagnostics.Stopwatch]::StartNew()
  $expected = "MiniLang Compiler 1.3.40"
  $exitCode = 0

  foreach ($flag in @("-version", "--version")) {
    $ErrorActionPreference = "Continue"
    $lines = @(& $CompilerPath $flag 2>&1 | ForEach-Object { "" + $_ })
    $currentExit = [int]$LASTEXITCODE
    foreach ($line in $lines) {
      Write-Host $line
      Write-LogLine $line
    }
    if ($currentExit -ne 0 -or ($lines -join "`n").Trim() -ne $expected) {
      $exitCode = 1
    }
  }

  $timer.Stop()
  return [pscustomobject]@{
    Name = $Name
    ExitCode = $exitCode
    Seconds = $timer.Elapsed.TotalSeconds
  }
}

function Invoke-ExpectedCompilerFailure {
  param(
    [string]$Name,
    [string]$CompilerPath,
    [string[]]$Arguments,
    [string]$ExpectedText
  )
  Write-Host ""
  Write-Host "== $Name =="
  Write-LogLine ""
  Write-LogLine "== $Name =="
  $timer = [System.Diagnostics.Stopwatch]::StartNew()
  $ErrorActionPreference = "Continue"
  $lines = @(& $CompilerPath @Arguments 2>&1 | ForEach-Object { "" + $_ })
  $nativeExit = [int]$LASTEXITCODE
  foreach ($line in $lines) { Write-Host $line; Write-LogLine $line }
  $passed = $nativeExit -ne 0 -and (($lines -join "`n") -like ("*" + $ExpectedText + "*"))
  $timer.Stop()
  return [pscustomobject]@{
    Name = $Name
    ExitCode = $(if ($passed) { 0 } else { 1 })
    Seconds = $timer.Elapsed.TotalSeconds
  }
}

function Compare-BinaryArtifacts {
  param(
    [string]$Name,
    [string]$ExpectedPath,
    [string]$ActualPath
  )

  $timer = [System.Diagnostics.Stopwatch]::StartNew()
  $same = (Test-Path -LiteralPath $ExpectedPath) -and (Test-Path -LiteralPath $ActualPath)
  $expectedHash = ""
  $actualHash = ""
  if ($same) {
    $expectedHash = (Get-FileHash -LiteralPath $ExpectedPath -Algorithm SHA256).Hash
    $actualHash = (Get-FileHash -LiteralPath $ActualPath -Algorithm SHA256).Hash
    $same = $expectedHash -ceq $actualHash
  }
  $timer.Stop()

  $label = if ($same) { "[PASS]" } else { "[FAIL]" }
  $detail = "$label $Name expected=$expectedHash actual=$actualHash"
  Write-Host $detail
  Write-LogLine $detail
  return [pscustomobject]@{
    Name = $Name
    ExitCode = $(if ($same) { 0 } else { 1 })
    Seconds = $timer.Elapsed.TotalSeconds
  }
}

function Test-LinuxRuntimeBlobLayout {
  param([string]$Name)

  $timer = [System.Diagnostics.Stopwatch]::StartNew()
  $sourcePath = Join-Path $Root "mlc\linux_runtime.ml"
  $source = Get-Content -LiteralPath $sourcePath -Raw
  $rawMatch = [regex]::Match(
    $source,
    'function _runtime_blob_raw\(\)\s+.*?return fromHex\("([0-9a-f]+)"\)',
    [System.Text.RegularExpressions.RegexOptions]::Singleline)
  $pthreadMatch = [regex]::Match(
    $source,
    'function _pthread_runtime_blob\(\)\s+return fromHex\("([0-9a-f]+)"\)',
    [System.Text.RegularExpressions.RegexOptions]::Singleline)
  $passed = $rawMatch.Success -and $pthreadMatch.Success

  $constant = @{}
  foreach ($constantName in @(
      "RUNTIME_LEGACY_THREAD_START", "RUNTIME_LEGACY_THREAD_END",
      "RUNTIME_PTHREAD_CREATE_PATCH", "RUNTIME_PTHREAD_WAIT_PATCH",
      "RUNTIME_PTHREAD_CLOSE_PATCH", "RUNTIME_SNPRINTF_PATCH")) {
    $match = [regex]::Match($source, "const $constantName = ([0-9]+)")
    if (-not $match.Success) {
      $passed = $false
    } else {
      $constant[$constantName] = [int]$match.Groups[1].Value
    }
  }

  if ($passed) {
    $rawHex = $rawMatch.Groups[1].Value
    $rawBytes = $rawHex.Length / 2
    $pthreadHex = $pthreadMatch.Groups[1].Value
    $pthreadBytes = $pthreadHex.Length / 2
    $start = $constant["RUNTIME_LEGACY_THREAD_START"]
    $end = $constant["RUNTIME_LEGACY_THREAD_END"]
    $finalBytes = $start + $pthreadBytes + ($rawBytes - $end)
    # Canonical forward-branch relaxation shortens both the syscall prefix and
    # pthread shim. The separate Python blob gate verifies every byte/label;
    # this dependency-free native gate pins the refreshed layout and imports,
    # including the libc snprintf thunk used for exact double formatting.
    $passed = ($rawBytes -eq 2458 -and $pthreadBytes -eq 1074 -and
               $start -eq 526 -and $end -eq 1390 -and $finalBytes -eq 2668)
    # The blob emitter consumes labels in source order; a correct inventory
    # with unsorted offsets would duplicate slices and silently change code.
    $previousOffset = -1
    foreach ($label in [regex]::Matches($source, 'RuntimeLabel\("([^"]+)", ([0-9]+)\)')) {
      $offset = [int]$label.Groups[2].Value
      if ($offset -lt $previousOffset -or $offset -ge $finalBytes) { $passed = $false }
      $previousOffset = $offset
    }

    # Every dynamic-import patch must land on an indirect
    # `call qword ptr [rip+disp32]` (FF 15) in the spliced blob so the ELF
    # loader can rewrite the displacement.
    $finalHex = $rawHex.Substring(0, $start * 2) + $pthreadHex + $rawHex.Substring($end * 2)
    foreach ($patchName in @(
        "RUNTIME_PTHREAD_CREATE_PATCH", "RUNTIME_PTHREAD_WAIT_PATCH",
        "RUNTIME_PTHREAD_CLOSE_PATCH", "RUNTIME_SNPRINTF_PATCH")) {
      $offset = $constant[$patchName]
      if ($offset -lt 2 -or $offset + 3 -ge $finalBytes) {
        $passed = $false
        continue
      }
      $opcode = $finalHex.Substring(($offset - 2) * 2, 4)
      if ($opcode -cne "ff15") { $passed = $false }
    }
  }

  $timer.Stop()
  $label = if ($passed) { "[PASS]" } else { "[FAIL]" }
  $detail = "$label $Name"
  Write-Host $detail
  Write-LogLine $detail
  return [pscustomobject]@{
    Name = $Name
    ExitCode = $(if ($passed) { 0 } else { 1 })
    Seconds = $timer.Elapsed.TotalSeconds
  }
}

function Test-OrderedComparisonJoins {
  # A runtime-only test cannot detect a semantically equivalent near jump.
  # Check all suppressed error joins in the actual PE without needing Python.
  param([string]$Image, [string]$Labels)
  if (!(Test-Path -LiteralPath $Image) -or !(Test-Path -LiteralPath $Labels)) { return $false }
  $code = [IO.File]::ReadAllBytes($Image)
  $text = [IO.File]::ReadAllText($Labels)
  $pe = [BitConverter]::ToInt32($code, 0x3c)
  $sectionCount = [BitConverter]::ToUInt16($code, $pe + 6)
  $section = $pe + 24 + [BitConverter]::ToUInt16($code, $pe + 20)
  $rawBase = -1
  $rawSize = 0
  $textRva = 0
  for ($i = 0; $i -lt $sectionCount; $i++) {
    $header = $section + 40 * $i
    if ([Text.Encoding]::ASCII.GetString($code, $header, 8).Trim([char]0) -eq '.text') {
      $rawBase = [BitConverter]::ToInt32($code, $header + 20)
      $rawSize = [BitConverter]::ToInt32($code, $header + 16)
      $textRva = [BitConverter]::ToInt32($code, $header + 12)
    }
  }
  if ($rawBase -lt 0) { return $false }
  $names = @('lessCaught', 'greaterCaught', 'lessEqualCaught', 'greaterEqualCaught',
             'lessArgument', 'greaterArgument', 'lessEqualArgument', 'greaterEqualArgument',
             'adjacentComparisons')
  foreach ($name in $names) {
    $block = [regex]::Match($text, '(?ms)^\[label\] fn_user_' + $name + ' .*?(?=^\[label\] fn_user_|\z)').Value
    $joins = [regex]::Matches($block, '(?m)^\[label\] cmp_nvoid_\d+ (\d+)')
    $expected = if ($name -eq 'adjacentComparisons') { 4 } else { 1 }
    if ($joins.Count -ne $expected) { return $false }
    foreach ($join in $joins) {
      # Label dumps contain RVAs, not raw section-relative byte offsets.
      $rva = [int]$join.Groups[1].Value
      $offset = $rva - $textRva
      if ($offset -lt 2 -or $offset + 29 -gt $rawSize) { return $false }
      if ($code[$rawBase + $offset - 2] -ne 0xEB -or $code[$rawBase + $offset - 1] -ne 29) { return $false }
      if ($block -notmatch ('(?m)^\[label\] bin_done_\d+ ' + ($rva + 29) + '(?:\r?\n|\z)')) { return $false }
    }
  }
  return $true
}

function Remove-TestArtifacts {
  if ($KeepArtifacts) { return }

  if (Test-Path -LiteralPath $script:ResolvedArtifactsDir) {
    $fullArtifacts = [System.IO.Path]::GetFullPath($script:ResolvedArtifactsDir)
    $markerMatches = $false
    if (Test-Path -LiteralPath $script:ArtifactOwnerMarker -PathType Leaf) {
      $markerValue = Get-Content -LiteralPath $script:ArtifactOwnerMarker -Raw
      $markerMatches = [string]::Equals(
        $markerValue.Trim(), $script:ArtifactOwnerToken,
        [System.StringComparison]::Ordinal)
    }
    if ($markerMatches -and (Test-PathContainedBy $fullArtifacts $script:ArtifactsBaseDir)) {
      Remove-Item -LiteralPath $fullArtifacts -Recurse -Force
    }
  }
}

if ($Compiler -eq "") {
  $Compiler = Join-Path $Root "build\mlc_win64.exe"
}
if ($ArtifactsDir -eq "") {
  $ArtifactsDir = Join-Path $Root "build\test-bin"
}
if ($LogPath -eq "") {
  $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
  $LogPath = Join-Path $Root ("build\test-logs\run-tests-" + $stamp + ".log")
}

$Compiler = Resolve-RepoPath $Compiler
$script:ArtifactsBaseDir = Resolve-RepoPath $ArtifactsDir
$script:ArtifactOwnerToken = [System.Guid]::NewGuid().ToString("N")
# Each invocation owns a fresh child directory. The caller-selected parent is
# never deleted, even when it already contains unrelated files or is outside
# this repository.
$script:ResolvedArtifactsDir = Join-Path $script:ArtifactsBaseDir ("run-" + $script:ArtifactOwnerToken)
$script:ArtifactOwnerMarker = Join-Path $script:ResolvedArtifactsDir ".minilang-test-artifacts-owner"
$script:ResolvedLogPath = Resolve-RepoPath $LogPath

if (-not (Test-Path -LiteralPath $Compiler)) {
  throw "Compiler not found: $Compiler"
}

New-Item -ItemType Directory -Force -Path $script:ResolvedArtifactsDir | Out-Null
Set-Content -LiteralPath $script:ArtifactOwnerMarker -Encoding ASCII -NoNewline -Value $script:ArtifactOwnerToken
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $script:ResolvedLogPath) | Out-Null
Set-Content -LiteralPath $script:ResolvedLogPath -Encoding UTF8 -Value @(
  "MiniLang test run",
  ("Root: " + $Root),
  ("Compiler: " + $Compiler)
)

$defaultArgs = @(
  "--heap-reserve", "4g",
  "--heap-commit", "512m",
  "--heap-shrink",
  "--heap-shrink-min", "128m",
  "--gc-limit", "384m"
)

$effectiveCompilerArgs = @()
if (-not $NoDefaultCompilerArgs) {
  $effectiveCompilerArgs += $defaultArgs
}
$effectiveCompilerArgs += $CompilerArgs

$results = @()
$overallTimer = [System.Diagnostics.Stopwatch]::StartNew()

try {
  $concatGuard = Join-Path $ScriptDir "check_hotpath_concats.ps1"
  & $concatGuard
  if ($LASTEXITCODE -ne 0) { throw "Compiler hot-path concatenation guard failed." }

  $results += Test-LinuxRuntimeBlobLayout "Linux pthread runtime blob layout"
  $results += Invoke-CompilerVersionCheck "compiler version CLI" $Compiler
  $formatterRegression = Join-Path $ScriptDir "test_formatter.ps1"
  $formatterArtifacts = Join-Path $script:ResolvedArtifactsDir "formatter"
  $results += Invoke-NativeStep "mlfmt modern syntax, idempotence and Windows/Linux parity" "powershell.exe" @(
    "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $formatterRegression,
    "-Compiler", $Compiler, "-ArtifactsDir", $formatterArtifacts)
  $stdTestSource = Join-Path $Root "tests\std_test_framework.ml"
  $stdTestExecutable = Join-Path $script:ResolvedArtifactsDir "std_test_framework.exe"
  $results += Invoke-NativeStep "compile std.test framework" $Compiler (@($stdTestSource, $stdTestExecutable, "-I", $Root) + $effectiveCompilerArgs)
  if ($results[-1].ExitCode -eq 0) {
    $results += Invoke-NativeStep "run std.test framework" $stdTestExecutable @()
  }
  $mltestScript = Join-Path $ScriptDir "run_mltest.ps1"
  $mltestArtifacts = Join-Path $script:ResolvedArtifactsDir "mltest"
  $results += Invoke-NativeStep "mltest tagged discovery and generated runner" "powershell.exe" @(
    "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $mltestScript,
    "-TestRoot", (Join-Path $Root "tests\mltest_fixture"), "-Compiler", $Compiler,
    "-ArtifactsDir", $mltestArtifacts)
  if ($results[-1].ExitCode -eq 0) {
    $results += Invoke-ExpectedCompilerFailure "mltest rejects tagged callbacks with parameters" `
      (Join-Path $mltestArtifacts "mltest.exe") `
      @("list", (Join-Path $Root "tests\mltest_invalid_fixture")) `
      "must have zero parameters"
  }
  $invalidLinuxFfiOutput = Join-Path $script:ResolvedArtifactsDir "invalid-linux-ffi.elf"
  $invalidLinuxFfiArgs = @((Join-Path $Root "tests\linux_windows_ffi_error.ml"), $invalidLinuxFfiOutput,
                           "-I", $Root, "--target", "linux-x64") + $effectiveCompilerArgs
  $results += Invoke-ExpectedCompilerFailure "linux-x64 rejects Windows DLL imports" $Compiler $invalidLinuxFfiArgs "cannot be imported by the linux-x64 target"
  $conflictingAbiOutput = Join-Path $script:ResolvedArtifactsDir "invalid-extern-abi.elf"
  $conflictingAbiArgs = @((Join-Path $Root "tests\extern_abi_conflict.ml"), $conflictingAbiOutput,
                          "-I", $Root, "--target", "linux-x64") + $effectiveCompilerArgs
  $results += Invoke-ExpectedCompilerFailure "extern aliases reject incompatible native ABI signatures" $Compiler $conflictingAbiArgs "incompatible ABI signature"
  foreach ($invalidCase in @(
    [pscustomobject]@{ Name = "static index type diagnostics"; Source = "static_index_type_invalid.ml"; Text = "Index must be an int; statically known type is 'float'" },
    [pscustomobject]@{ Name = "static index bounds diagnostics"; Source = "static_index_bounds_invalid.ml"; Text = "Index 3 is out of bounds for statically known length 3" },
    [pscustomobject]@{ Name = "static struct member diagnostics"; Source = "static_struct_member_invalid.ml"; Text = "Struct 'Player' has no member 'missing'" }
  )) {
    $invalidOutput = Join-Path $script:ResolvedArtifactsDir ($invalidCase.Source + ".exe")
    $invalidArgs = @((Join-Path $Root ("tests\" + $invalidCase.Source)), $invalidOutput, "-I", $Root) + $effectiveCompilerArgs
    $results += Invoke-ExpectedCompilerFailure $invalidCase.Name $Compiler $invalidArgs $invalidCase.Text
  }

  # Cross-compile representative static, dynamic-FFI and threaded Linux ELF
  # programs, then execute them through WSL on the Windows test host.
  if ($null -ne (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    $linuxMltestImage = Join-Path $script:ResolvedArtifactsDir "mltest.elf"
    $linuxMltestArgs = @((Join-Path $Root "tools\mltest.ml"), $linuxMltestImage,
                         "-I", $Root, "--target", "linux-x64") + $effectiveCompilerArgs
    $results += Invoke-NativeStep "compile Linux mltest discovery" $Compiler $linuxMltestArgs
    if ($results[-1].ExitCode -eq 0) {
      $linuxMltestPath = @(& wsl.exe wslpath -a -u ($linuxMltestImage.Replace('\', '/')) 2>&1)[0]
      $linuxFixturePath = @(& wsl.exe wslpath -a -u ((Join-Path $Root "tests\mltest_fixture").Replace('\', '/')) 2>&1)[0]
      & wsl.exe chmod +x $linuxMltestPath
      $results += Invoke-NativeStep "run Linux mltest discovery" "wsl.exe" @(
        "timeout", "120s", $linuxMltestPath, "list", $linuxFixturePath)
    }

    $linuxCases = @(
      [pscustomobject]@{ Name = "Linux optimizer safety"; Source = "optimizer_safety.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux dynamic ordered comparisons"; Source = "ordered_comparison.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux packing format"; Source = "packing_format.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux native packing workload"; Source = "native_packing_workload.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux target smoke"; Source = "linux_target_smoke.ml"; RunArgs = @("one", "two") },
      [pscustomobject]@{ Name = "Linux SysV FFI"; Source = "linux_ffi.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux double out FFI"; Source = "linux_ffi_out_double.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux exact library spelling"; Source = "linux_ffi_whitespace_library.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux FFI resolution errors"; Source = "linux_ffi_resolution_error.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux concurrent FFI resolution"; Source = "linux_ffi_concurrent_resolution.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux float formatting matches Windows"; Source = "linux_float_format.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux shared heap and threads"; Source = "thread_features.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux atomic Thread.Start"; Source = "thread_concurrent_start.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux thread lifecycle races"; Source = "thread_lifecycle_races.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux managed thread pool"; Source = "thread_pool.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux bounded concat and typed scalar replacement"; Source = "codegen_bounded_fusion.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux decode/slice fusion"; Source = "decode_slice_fusion.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux decode/slice worker roots"; Source = "decode_slice_threads.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux standard library"; Source = "stdlib_unit_tests.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux std.test framework"; Source = "std_test_framework.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux threading standard library"; Source = "threading_stdlib.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux platform crypto"; Source = "crypto_cng.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux auto-seeded random"; Source = "random_auto_seeded.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux compression codecs"; Source = "compression_codecs.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux ECDSA-P256"; Source = "ecdsa_p256.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux modern crypto vectors"; Source = "crypto_modern.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux shared-value snapshots"; Source = "shared_value.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux platform services"; Source = "platform_services.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux standard-library OOP services"; Source = "stdlib_oop_services.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux extern/user basename collision"; Source = "extern_user_name_collision\main.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux GC safepoint publication"; Source = "gc_back_to_back_safepoint.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux typeof_literal_checks"; Source = "typeof_literal_checks.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux type_query_resolution"; Source = "type_query_resolution.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux typeof_declared_call"; Source = "typeof_declared_call.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux inline_error_boundaries"; Source = "inline_error_boundaries.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux OOP small method set"; Source = "oop_monomorphic_dispatch.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux language extensions"; Source = "language_extensions.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux operator overloading"; Source = "operator_overloading.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux mixed concat with operator overloads"; Source = "mixed_concat_overloads.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux runtime codegen"; Source = "runtime_codegen.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux native semantics regressions"; Source = "native_semantics_regression.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux struct namespace arity"; Source = "struct_namespace_identity/arity_collision.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux struct namespace field order"; Source = "struct_namespace_identity/field_order.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux struct namespace typed returns"; Source = "struct_namespace_identity/typed_returns.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux struct namespace lexical bindings"; Source = "struct_namespace_identity/lexical_bindings.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux struct namespace global fallback"; Source = "struct_namespace_identity/global_fallback.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux struct namespace default context"; Source = "struct_namespace_identity/default_context.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux struct namespace builtin methods"; Source = "struct_namespace_identity/builtin_methods.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux nested constant loops"; Source = "nested_constant_loops.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux default stack arguments"; Source = "language_default_stack_args.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux namespace builtin names"; Source = "namespace_builtins.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux memory management"; Source = "memory_management.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux heap ceiling"; Source = "memory_heap_ceiling.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux GC thread lifetime"; Source = "gc_thread_lifetime.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux GC handoff lifetime"; Source = "gc_handoff_lifetime.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux GC bitmap words"; Source = "gc_bitmap_words.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux FFI cstr returns"; Source = "ffi_cstr_return.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux allocation cursor"; Source = "memory_fragmentation_cursor.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux GC metadata"; Source = "memory_gc_metadata.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux memory purge"; Source = "memory_purge.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux async variadics"; Source = "language_async_variadic.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux escaping variadics"; Source = "variadic_escape_lifetime.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux default lambda lowering"; Source = "language_default_lambda.ml"; RunArgs = @() },
      [pscustomobject]@{ Name = "Linux imported interfaces"; Source = "language_imported_interface.ml"; RunArgs = @() }
    )
    foreach ($linuxCase in $linuxCases) {
      $linuxSource = Join-Path $Root ("tests\" + $linuxCase.Source)
      $linuxStem = [System.IO.Path]::GetFileNameWithoutExtension($linuxCase.Source)
      $linuxImage = Join-Path $script:ResolvedArtifactsDir ($linuxStem + ".elf")
      $linuxArgs = @($linuxSource, $linuxImage, "-I", $Root, "--target", "linux-x64") + $effectiveCompilerArgs
      # This fixture specifically validates the unconfigured adaptive policy.
      if ($linuxCase.Source -eq "memory_management.ml") { $linuxArgs = @($linuxSource, $linuxImage, "-I", $Root, "--target", "linux-x64") }
      if ($linuxCase.Source -eq "memory_heap_ceiling.ml") { $linuxArgs = @($linuxSource, $linuxImage, "-I", $Root, "--target", "linux-x64", "--heap-reserve", "40m", "--heap-commit", "32m") }
      if ($linuxCase.Source -eq "memory_gc_metadata.ml") { $linuxArgs += @("--heap-shrink", "--heap-shrink-min", "1m") }
      if ($linuxCase.Source -eq "memory_purge.ml") { $linuxArgs += @("--heap-shrink", "--heap-shrink-min", "1m") }
      $results += Invoke-NativeStep ("compile " + $linuxCase.Name) $Compiler $linuxArgs
      if ($results[-1].ExitCode -ne 0) { continue }
      $magic = [System.IO.File]::ReadAllBytes($linuxImage)
      if ($magic.Length -lt 4 -or $magic[0] -ne 0x7F -or $magic[1] -ne 0x45 -or $magic[2] -ne 0x4C -or $magic[3] -ne 0x46) {
        $results += [pscustomobject]@{ Name = ("verify " + $linuxCase.Name + " ELF magic"); ExitCode = 1; Seconds = 0.0 }
        continue
      }
      $linuxPath = @(& wsl.exe wslpath -a -u ($linuxImage.Replace('\', '/')) 2>&1)[0]
      & wsl.exe chmod +x $linuxPath
      $results += Invoke-NativeStep ("run " + $linuxCase.Name) "wsl.exe" (@("timeout", "120s", $linuxPath) + $linuxCase.RunArgs)
    }

    # A packed shared object unpacks itself from DT_INIT, so an ordinary consumer
    # must link against and load it exactly like the unpacked library.
    $sharedRoot = Join-Path $script:ResolvedArtifactsDir "shared-pack"
    $sharedPlainDir = Join-Path $sharedRoot "plain"
    $sharedPackedDir = Join-Path $sharedRoot "packed"
    $sharedRestoredDir = Join-Path $sharedRoot "restored"
    foreach ($sharedDir in @($sharedPlainDir, $sharedPackedDir, $sharedRestoredDir)) {
      New-Item -ItemType Directory -Force -Path $sharedDir | Out-Null
    }
    $sharedName = "native_packing_shared.so"
    $sharedPlain = Join-Path $sharedPlainDir $sharedName
    $sharedPacked = Join-Path $sharedPackedDir $sharedName
    $sharedRestored = Join-Path $sharedRestoredDir $sharedName
    $sharedSource = Join-Path $Root "tests\native_packing_shared.ml"
    $sharedArgs = @($sharedSource, $sharedPlain, "-I", $Root, "--target", "linux-x64",
                    "--emit", "library") + $effectiveCompilerArgs
    $results += Invoke-NativeStep "compile Linux shared library" $Compiler $sharedArgs
    if ($results[-1].ExitCode -eq 0) {
      $results += Invoke-NativeStep "pack Linux shared library" $Compiler @("--pack-exe", $sharedPlain, $sharedPacked)
    }
    if ($results[-1].ExitCode -eq 0) {
      $plainSize = (Get-Item -LiteralPath $sharedPlain).Length
      $packedSize = (Get-Item -LiteralPath $sharedPacked).Length
      $shrank = $packedSize -lt $plainSize
      $results += [pscustomobject]@{ Name = "packed Linux shared library is smaller"; ExitCode = $(if ($shrank) { 0 } else { 1 }); Seconds = 0.0 }
      $results += Invoke-NativeStep "restore Linux shared library" $Compiler @("--unpack-exe", $sharedPacked, $sharedRestored)
      if ($results[-1].ExitCode -eq 0) {
        $restoredExact = (Get-FileHash -Algorithm SHA256 -LiteralPath $sharedPlain).Hash -eq `
                         (Get-FileHash -Algorithm SHA256 -LiteralPath $sharedRestored).Hash
        $results += [pscustomobject]@{ Name = "restored Linux shared library matches"; ExitCode = $(if ($restoredExact) { 0 } else { 1 }); Seconds = 0.0 }
      }
      $sharedConsumer = Join-Path $sharedRoot "consumer.elf"
      $sharedConsumerSource = Join-Path (Join-Path $sharedRoot "consumer") "consumer.ml"
      New-Item -ItemType Directory -Force -Path (Split-Path -Parent $sharedConsumerSource) | Out-Null
      Copy-Item -LiteralPath (Join-Path $Root "tests\native_packing_shared_consumer.ml") -Destination $sharedConsumerSource -Force
      $sharedConsumerArgs = @($sharedConsumerSource, $sharedConsumer,
                              "-I", $sharedPackedDir, "--target", "linux-x64") + $effectiveCompilerArgs
      $results += Invoke-NativeStep "compile packed shared library consumer" $Compiler $sharedConsumerArgs
      if ($results[-1].ExitCode -eq 0) {
        $consumerPath = @(& wsl.exe wslpath -a -u ($sharedConsumer.Replace('\', '/')) 2>&1)[0]
        $sharedLibraryPath = @(& wsl.exe wslpath -a -u ($sharedPackedDir.Replace('\', '/')) 2>&1)[0]
        & wsl.exe chmod +x $consumerPath
        $sharedOutput = ("" + ((& wsl.exe "env" ("LD_LIBRARY_PATH=" + $sharedLibraryPath) $consumerPath 2>&1) -join "`n"))
        $sharedRan = $LASTEXITCODE -eq 0 -and $sharedOutput.Contains("native shared total 55 / native shared pack [OK]")
        Write-LogLine $sharedOutput
        $results += [pscustomobject]@{ Name = "run packed Linux shared library"; ExitCode = $(if ($sharedRan) { 0 } else { 1 }); Seconds = 0.0 }
      }
    }

    $linuxObjectImage = Join-Path $script:ResolvedArtifactsDir "linux_target_smoke_object.elf"
    $linuxObjectArgs = @((Join-Path $Root "tests\linux_target_smoke.ml"), $linuxObjectImage,
                         "-I", $Root, "--target", "linux-x64", "--object-pipeline") + $effectiveCompilerArgs
    $results += Invoke-NativeStep "compile Linux object-pipeline parity" $Compiler $linuxObjectArgs
    if ($results[-1].ExitCode -eq 0) {
      $linuxMonoImage = Join-Path $script:ResolvedArtifactsDir "linux_target_smoke.elf"
      $results += Compare-BinaryArtifacts "Linux --object-pipeline compatibility byte identity" $linuxMonoImage $linuxObjectImage
    }
  }

  $runnerSrc = Join-Path $Root "tests\runtests.ml"
  $runnerExe = Join-Path $script:ResolvedArtifactsDir "runtests.exe"

  if (-not $SkipRunnerBuild) {
    $runnerBuildArgs = @($runnerSrc, $runnerExe, "-I", $Root) + $effectiveCompilerArgs
    $results += Invoke-NativeStep "compile ML test runner" $Compiler $runnerBuildArgs
    if ($results[-1].ExitCode -ne 0) { throw "Failed to compile test runner." }
  } elseif (-not (Test-Path -LiteralPath $runnerExe)) {
    throw "Test runner not found: $runnerExe"
  }

  $innerArtifacts = Join-Path $script:ResolvedArtifactsDir "inner"
  New-Item -ItemType Directory -Force -Path $innerArtifacts | Out-Null
  $runnerArgs = @($Compiler, $innerArtifacts) + $effectiveCompilerArgs
  $results += Invoke-NativeStep "run ML test harness" $runnerExe $runnerArgs

  $nativePrimitiveCases = @(
    [pscustomobject]@{ Name = "safe indexing, integer conversion, div and struct defaults"; Source = "safe_indexing_and_integer_conversions.ml" },
    [pscustomobject]@{ Name = "long string concat chains compile iteratively"; Source = "long_string_concat.ml" },
    [pscustomobject]@{ Name = "mixed concat with operator overloads"; Source = "mixed_concat_overloads.ml" },
    [pscustomobject]@{ Name = "runtime codegen"; Source = "runtime_codegen.ml" },
    [pscustomobject]@{ Name = "memory management"; Source = "memory_management.ml" },
    [pscustomobject]@{ Name = "heap ceiling"; Source = "memory_heap_ceiling.ml" },
    [pscustomobject]@{ Name = "NaN normalization"; Source = "numeric_nan_normalization.ml" },
    [pscustomobject]@{ Name = "complete allocation totals and GC work timing"; Source = "gc_allocation_totals.ml" },
    [pscustomobject]@{ Name = "atomic threaded allocation totals"; Source = "gc_allocation_totals_threads.ml" },
    [pscustomobject]@{ Name = "default-only first-class GC reference"; Source = "gc_stats_default_reference.ml" },
    [pscustomobject]@{ Name = "default-only native thread factory"; Source = "thread_default_reference.ml" },
    [pscustomobject]@{ Name = "GC thread lifetime"; Source = "gc_thread_lifetime.ml" },
    [pscustomobject]@{ Name = "GC handoff lifetime"; Source = "gc_handoff_lifetime.ml" },
    [pscustomobject]@{ Name = "GC bitmap words"; Source = "gc_bitmap_words.ml" },
    [pscustomobject]@{ Name = "GC asynchronous fallback"; Source = "gc_async_fallback.ml" },
    [pscustomobject]@{ Name = "concurrent GC free-range reuse"; Source = "gc_concurrent_reuse.ml" },
    [pscustomobject]@{ Name = "concurrent GC fragmented reuse"; Source = "gc_concurrent_reuse_fragments.ml" },
    [pscustomobject]@{ Name = "concurrent GC address-order reuse"; Source = "gc_concurrent_order.ml" },
    [pscustomobject]@{ Name = "concurrent GC size classes and partial TLABs"; Source = "gc_concurrent_bins.ml" },
    [pscustomobject]@{ Name = "FFI cstr returns"; Source = "ffi_cstr_return.ml" },
    [pscustomobject]@{ Name = "allocation cursor"; Source = "memory_fragmentation_cursor.ml" },
    [pscustomobject]@{ Name = "GC metadata"; Source = "memory_gc_metadata.ml" },
    [pscustomobject]@{ Name = "memory purge"; Source = "memory_purge.ml" },
    [pscustomobject]@{ Name = "bounded concat and typed scalar replacement"; Source = "codegen_bounded_fusion.ml" },
    [pscustomobject]@{ Name = "decode/slice fusion"; Source = "decode_slice_fusion.ml" },
    [pscustomobject]@{ Name = "decode/slice worker roots"; Source = "decode_slice_threads.ml" },
    [pscustomobject]@{ Name = "compiler scope indexes"; Source = "compiler_scope_index.ml" },
    [pscustomobject]@{ Name = "compiler qualification cache"; Source = "compiler_qualification_cache.ml" },
    [pscustomobject]@{ Name = "checksum runtime"; Source = "checksum_runtime.ml" },
    [pscustomobject]@{ Name = "ISA runtime"; Source = "isa_runtime.ml" },
    [pscustomobject]@{ Name = "native semantics regressions"; Source = "native_semantics_regression.ml" },
    [pscustomobject]@{ Name = "SIMD search differential"; Source = "simd_search.ml" },
    [pscustomobject]@{ Name = "platform crypto vectors"; Source = "crypto_cng.ml" },
    [pscustomobject]@{ Name = "auto-seeded random"; Source = "random_auto_seeded.ml" },
    [pscustomobject]@{ Name = "portable compression codecs"; Source = "compression_codecs.ml" },
    [pscustomobject]@{ Name = "ECDSA-P256 signature verification"; Source = "ecdsa_p256.ml" },
    [pscustomobject]@{ Name = "modern crypto vectors"; Source = "crypto_modern.ml" },
    [pscustomobject]@{ Name = "portable shared-value snapshots"; Source = "shared_value.ml" },
    [pscustomobject]@{ Name = "portable platform services"; Source = "platform_services.ml" },
    [pscustomobject]@{ Name = "standard-library OOP services"; Source = "stdlib_oop_services.ml" },
    [pscustomobject]@{ Name = "extern/user basename collision"; Source = "extern_user_name_collision\main.ml" }
  )
  foreach ($nativeCase in $nativePrimitiveCases) {
    $nativeSource = Join-Path $Root ("tests\" + $nativeCase.Source)
    $nativeStem = [System.IO.Path]::GetFileNameWithoutExtension($nativeCase.Source)
    $nativeExe = Join-Path $script:ResolvedArtifactsDir ($nativeStem + ".exe")
    $nativeArgs = @($nativeSource, $nativeExe, "-I", $Root) + $effectiveCompilerArgs
    if ($nativeCase.Source -eq "memory_management.ml") { $nativeArgs = @($nativeSource, $nativeExe, "-I", $Root) }
    if ($nativeCase.Source -eq "memory_heap_ceiling.ml") { $nativeArgs = @($nativeSource, $nativeExe, "-I", $Root, "--heap-reserve", "40m", "--heap-commit", "32m") }
    # Concurrent GC deliberately excludes the suite's default heap-shrink flag.
    if ($nativeCase.Source -eq "gc_concurrent_reuse.ml") { $nativeArgs = @($nativeSource, $nativeExe, "-I", $Root, "--gc-concurrent", "--heap-reserve", "512m", "--heap-commit", "16m") }
    if ($nativeCase.Source -eq "gc_concurrent_reuse_fragments.ml") { $nativeArgs = @($nativeSource, $nativeExe, "-I", $Root, "--gc-concurrent") }
    if ($nativeCase.Source -eq "gc_concurrent_order.ml") { $nativeArgs = @($nativeSource, $nativeExe, "-I", $Root, "--gc-concurrent") }
    if ($nativeCase.Source -eq "gc_concurrent_bins.ml") { $nativeArgs = @($nativeSource, $nativeExe, "-I", $Root, "--gc-concurrent") }
    if ($nativeCase.Source -eq "memory_gc_metadata.ml") { $nativeArgs += @("--heap-shrink", "--heap-shrink-min", "1m") }
    if ($nativeCase.Source -eq "memory_purge.ml") { $nativeArgs += @("--heap-shrink", "--heap-shrink-min", "1m") }
    $results += Invoke-NativeStep ("compile " + $nativeCase.Name) $Compiler $nativeArgs
    if ($results[-1].ExitCode -eq 0) {
      $results += Invoke-NativeStep ("run " + $nativeCase.Name) $nativeExe @()
    }
  }

  # Use a deliberately small initial commitment to exercise the allocator's
  # grow-before-emergency-GC path independently of the normal suite defaults.
  $heapGrowthSource = Join-Path $Root "tests\heap_growth_precedes_gc.ml"
  $heapGrowthExe = Join-Path $script:ResolvedArtifactsDir "heap_growth_precedes_gc.exe"
  $heapGrowthArgs = @(
    $heapGrowthSource, $heapGrowthExe, "-I", $Root,
    "--heap-reserve", "64m", "--heap-commit", "1m",
    "--heap-grow", "1m", "--gc-limit", "64m"
  )
  $results += Invoke-NativeStep "compile heap growth before emergency GC" $Compiler $heapGrowthArgs
  if ($results[-1].ExitCode -eq 0) {
    $results += Invoke-NativeStep "run heap growth before emergency GC" $heapGrowthExe @()
  }

  # Keep heap trimming behavior aligned with the Python backend. This catches a
  # missing post-GC decommit block even when ordinary programs remain correct.
  $heapShrinkSource = Join-Path $Root "tests\heap_shrink.ml"
  $heapShrinkExe = Join-Path $script:ResolvedArtifactsDir "heap_shrink.exe"
  $heapShrinkArgs = @(
    $heapShrinkSource, $heapShrinkExe, "-I", $Root,
    "--heap-reserve", "128m", "--heap-commit", "64m",
    "--heap-shrink", "--heap-shrink-min", "16m", "--gc-limit", "64m"
  )
  $results += Invoke-NativeStep "compile heap shrink" $Compiler $heapShrinkArgs
  if ($results[-1].ExitCode -eq 0) {
    $results += Invoke-NativeStep "run heap shrink" $heapShrinkExe @()
  }

  if ($null -ne (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    $heapShrinkLinux = Join-Path $script:ResolvedArtifactsDir "heap_shrink.elf"
    $heapShrinkLinuxArgs = @(
      $heapShrinkSource, $heapShrinkLinux, "-I", $Root, "--target", "linux-x64",
      "--heap-reserve", "128m", "--heap-commit", "64m",
      "--heap-shrink", "--heap-shrink-min", "16m", "--gc-limit", "64m"
    )
    $results += Invoke-NativeStep "compile Linux heap shrink" $Compiler $heapShrinkLinuxArgs
    if ($results[-1].ExitCode -eq 0) {
      $heapShrinkLinuxPath = @(& wsl.exe wslpath -a -u ($heapShrinkLinux.Replace('\', '/')) 2>&1)[0]
      & wsl.exe chmod +x $heapShrinkLinuxPath
      $results += Invoke-NativeStep "run Linux heap shrink" "wsl.exe" @("timeout", "120s", $heapShrinkLinuxPath)
    }
  }

  # The object pipeline is a serialization boundary for one canonical codegen
  # stream. Guard both optimization-heavy and cross-module programs so layout,
  # constant pooling and module initialization cannot drift from normal builds.
  $parityCompilerArgs = @($effectiveCompilerArgs | Where-Object { $_ -ne "--object-pipeline" })
  $objectParityCases = @(
    [pscustomobject]@{ Name = "optimizer safety"; Source = Join-Path $Root "tests\optimizer_safety.ml"; Includes = @($Root); Args = @() },
    [pscustomobject]@{ Name = "Linux optimizer safety"; Source = Join-Path $Root "tests\optimizer_safety.ml"; Includes = @($Root); Args = @("--target", "linux-x64") },
    [pscustomobject]@{
      Name = "variadic escape lifetime"
      Source = Join-Path $Root "tests\variadic_escape_lifetime.ml"
      Includes = @($Root)
      Args = @()
    },
    [pscustomobject]@{
      Name = "Linux variadic escape lifetime"
      Source = Join-Path $Root "tests\variadic_escape_lifetime.ml"
      Includes = @($Root)
      Args = @("--target", "linux-x64")
    },
    [pscustomobject]@{
      Name = "entry initializer inline"
      Source = Join-Path $Root "tests\object_entry_inline.ml"
      Includes = @($Root)
      Args = @()
    },
    [pscustomobject]@{
      Name = "codegen optimizations"
      Source = Join-Path $Root "tests\codegen_optimizations.ml"
      Includes = @($Root)
      Args = @()
    },
    [pscustomobject]@{
      Name = "module initialization"
      Source = Join-Path $Root "tests\ported_py\test_module_init_order\main_modinit_order.ml"
      Includes = @((Join-Path $Root "tests\ported_py\test_module_init_order"), $Root)
      Args = @()
    },
    [pscustomobject]@{
      Name = "conditional compilation"
      Source = Join-Path $Root "tests\conditional_compilation.ml"
      Includes = @($Root)
      Args = @("-DFEATURE=true", '-DLABEL="enabled"')
    },
    [pscustomobject]@{
      Name = "synchronized globals"
      Source = Join-Path $Root "tests\thread_features.ml"
      Includes = @($Root)
      Args = @()
    },
    [pscustomobject]@{
      Name = "language extensions"
      Source = Join-Path $Root "tests\language_extensions.ml"
      Includes = @($Root)
      Args = @()
    },
    [pscustomobject]@{
      Name = "operator overloading"
      Source = Join-Path $Root "tests\operator_overloading.ml"
      Includes = @($Root)
      Args = @()
    },
    [pscustomobject]@{
      Name = "typed struct field guards"
      Source = Join-Path $Root "tests\language_type_guard_object.ml"
      Includes = @($Root)
      Args = @()
    }
    [pscustomobject]@{
      Name = "mixed concat with operator overloads"
      Source = Join-Path $Root "tests\mixed_concat_overloads.ml"
      Includes = @($Root)
      Args = @()
    }
    [pscustomobject]@{
      Name = "runtime codegen"
      Source = Join-Path $Root "tests\runtime_codegen.ml"
      Includes = @($Root)
      Args = @()
    }
  )
  foreach ($parityCase in $objectParityCases) {
    $stem = ($parityCase.Name -replace '[^A-Za-z0-9]+', '_').Trim('_').ToLowerInvariant()
    $monoExe = Join-Path $script:ResolvedArtifactsDir ($stem + "_monolithic.exe")
    $objectExe = Join-Path $script:ResolvedArtifactsDir ($stem + "_object.exe")
    $includeArgs = @()
    foreach ($includeRoot in $parityCase.Includes) {
      $includeArgs += @("-I", $includeRoot)
    }
    $monoArgs = @($parityCase.Source, $monoExe) + $includeArgs + $parityCompilerArgs + $parityCase.Args
    $objectArgs = @($parityCase.Source, $objectExe) + $includeArgs + $parityCompilerArgs + $parityCase.Args + @("--object-pipeline")
    $results += Invoke-NativeStep ("compile parity monolithic: " + $parityCase.Name) $Compiler $monoArgs
    if ($results[-1].ExitCode -ne 0) { continue }
    $results += Invoke-NativeStep ("compile parity object: " + $parityCase.Name) $Compiler $objectArgs
    if ($results[-1].ExitCode -ne 0) { continue }
    $results += Compare-BinaryArtifacts ("object byte identity: " + $parityCase.Name) $monoExe $objectExe
    if ($parityCase.Name -eq "variadic escape lifetime" -or $parityCase.Name -eq "mixed concat with operator overloads" -or $parityCase.Name -eq "runtime codegen") {
      $results += Invoke-NativeStep ("run object " + $parityCase.Name) $objectExe @()
    }

    # Exercise the standalone streaming linker against retained canonical
    # objects, independently of the coordinator that emitted them.
    if ($parityCase.Name -eq "codegen optimizations") {
      $objectStem = [System.IO.Path]::GetFileNameWithoutExtension($objectExe)
      $objectDir = Join-Path (Join-Path (Split-Path -Parent $objectExe) "tmp") $objectStem
      $relinkedExe = Join-Path $script:ResolvedArtifactsDir ($stem + "_relinked.exe")
      $relinkArgs = @($parityCase.Source, $relinkedExe, "--link-obj-dir", $objectDir) + $parityCompilerArgs
      $results += Invoke-NativeStep "relink retained object directory" $Compiler $relinkArgs
      if ($results[-1].ExitCode -eq 0) {
        $results += Compare-BinaryArtifacts "standalone object relink byte identity" $objectExe $relinkedExe
      }
    }
  }

  $inputSrc = Join-Path $Root "tests\input_length_regression.ml"
  $inputExe = Join-Path $script:ResolvedArtifactsDir "input_length_regression.exe"
  $inputBuildArgs = @($inputSrc, $inputExe, "-I", $Root) + $effectiveCompilerArgs
  $results += Invoke-NativeStep "compile input ABI regression" $Compiler $inputBuildArgs
  if ($results[-1].ExitCode -eq 0) {
    Write-Host ""
    Write-Host "== run input ABI regression =="
    Write-LogLine ""
    Write-LogLine "== run input ABI regression =="
    $inputTimer = [System.Diagnostics.Stopwatch]::StartNew()
    $inputOutput = @(@("show tables;", "\q") | & $inputExe 2>&1 | ForEach-Object { "" + $_ })
    $inputExit = $LASTEXITCODE
    $inputTimer.Stop()
    foreach ($line in $inputOutput) {
      Write-Host $line
      Write-LogLine $line
    }
    if ($inputExit -eq 0 -and -not ($inputOutput -contains "[OK] input ABI length")) {
      $inputExit = 1
    }
    $results += [pscustomobject]@{
      Name = "run input ABI regression"
      ExitCode = $inputExit
      Seconds = $inputTimer.Elapsed.TotalSeconds
    }
  }

  # Keep the constant-loop optimization bounded by one shared statement and
  # expression budget. The simple loops in main should disappear, whereas the
  # TLS-shaped condition in budgetedLoop must retain a real loop.
  $unrollSrc = Join-Path $Root "tests\for_unroll_budget.ml"
  $unrollExe = Join-Path $script:ResolvedArtifactsDir "for_unroll_budget.exe"
  $unrollLabels = Join-Path $script:ResolvedArtifactsDir "for_unroll_budget.labels"
  $unrollArgs = @(
    $unrollSrc, $unrollExe, "-I", $Root,
    "--dump-labels", $unrollLabels
  ) + $effectiveCompilerArgs
  $results += Invoke-NativeStep "compile bounded for-unroll regression" $Compiler $unrollArgs
  if ($results[-1].ExitCode -eq 0) {
    $results += Invoke-NativeStep "run bounded for-unroll regression" $unrollExe @()
    $unrollOk = Test-Path -LiteralPath $unrollLabels
    if ($unrollOk) {
      $unrollText = Get-Content -LiteralPath $unrollLabels -Raw
      $mainBlock = [regex]::Match($unrollText, '(?ms)^\[label\] fn_user_main .*?(?=^\[label\] fn_user_|\z)').Value
      $budgetBlock = [regex]::Match($unrollText, '(?ms)^\[label\] fn_user_budgetedLoop .*?(?=^\[label\] fn_user_|\z)').Value
      $nestedBlock = [regex]::Match($unrollText, '(?ms)^\[label\] fn_user_nestedCondition .*?(?=^\[label\] fn_user_|\z)').Value
      $literalBlock = [regex]::Match($unrollText, '(?ms)^\[label\] fn_user_literalBudget .*?(?=^\[label\] fn_user_|\z)').Value
      $unrollOk = $mainBlock.Length -gt 0 -and $budgetBlock.Length -gt 0 -and
                  $mainBlock -notmatch 'for_top_|for_cont_|for_end_|__for_end_|__for_step_' -and
                  $budgetBlock.Contains('for_top_') -and $budgetBlock.Contains('for_end_') -and
                  $nestedBlock.Contains('for_top_') -and $nestedBlock.Contains('for_end_') -and
                  $literalBlock.Length -gt 0 -and $literalBlock -notmatch 'for_top_|for_end_'
    }
    $unrollResult = [pscustomobject]@{
      Name = "verify bounded for-unroll structure"
      ExitCode = $(if ($unrollOk) { 0 } else { 1 })
      Seconds = 0.0
    }
    $results += $unrollResult
    $unrollLabel = if ($unrollOk) { "[PASS]" } else { "[FAIL]" }
    Write-Host ($unrollLabel + " bounded for-unroll structure")
    Write-LogLine ($unrollLabel + " bounded for-unroll structure")
  }

  $methodGlobalsExe = Join-Path $script:ResolvedArtifactsDir "method_globals.exe"
  $results += Invoke-NativeStep "compile method globals regression" $Compiler (@(
    (Join-Path $Root "tests\method_globals.ml"), $methodGlobalsExe, "-I", $Root
  ) + $effectiveCompilerArgs)
  if ($results[-1].ExitCode -eq 0) {
    $results += Invoke-NativeStep "run method globals regression" $methodGlobalsExe @()
  }

  $listingSrc = Join-Path $Root "tests\native_raw_value_smoke.ml"
  foreach ($fixture in @("type_flow_context", "type_flow_rebinding", "gui_input", "ordered_comparison")) {
    $fixtureExe = Join-Path $script:ResolvedArtifactsDir ($fixture + ".exe")
    $fixtureArgs = @((Join-Path $Root ("tests\" + $fixture + ".ml")), $fixtureExe, "-I", $Root)
    if ($fixture -eq "gui_input") { $fixtureArgs += @("--subsystem", "windows") }
    $orderedLabels = Join-Path $script:ResolvedArtifactsDir "ordered_comparison.labels"
    if ($fixture -eq "ordered_comparison") { $fixtureArgs += @("--no-object-pipeline", "--dump-labels", $orderedLabels) }
    $results += Invoke-NativeStep ("compile " + $fixture) $Compiler ($fixtureArgs + $effectiveCompilerArgs)
    if ($results[-1].ExitCode -eq 0) {
      $results += Invoke-NativeStep ("run " + $fixture) $fixtureExe @()
      if ($fixture -eq "ordered_comparison") {
        $joinsOk = Test-OrderedComparisonJoins $fixtureExe $orderedLabels
        $results += [pscustomobject]@{ Name = "ordered comparison rel8 joins"; ExitCode = $(if ($joinsOk) { 0 } else { 1 }); Seconds = 0.0 }
        $joinsLabel = if ($joinsOk) { "[PASS]" } else { "[FAIL]" }
        Write-Host ($joinsLabel + " ordered comparison rel8 joins")
        Write-LogLine ($joinsLabel + " ordered comparison rel8 joins")
      }
    }
  }
  $listingExe = Join-Path $script:ResolvedArtifactsDir "asm_listing_smoke.exe"
  $listingPath = Join-Path $script:ResolvedArtifactsDir "asm_listing_smoke.asm"
  $listingArgs = @(
    $listingSrc, $listingExe, "-I", $Root,
    "--asm", "--asm-out", $listingPath, "--asm-data", "--asm-pe"
  ) + $effectiveCompilerArgs
  $results += Invoke-NativeStep "compile assembly listing smoke" $Compiler $listingArgs
  if ($results[-1].ExitCode -eq 0) {
    $listingOk = Test-Path -LiteralPath $listingPath
    if ($listingOk) {
      $listingText = Get-Content -LiteralPath $listingPath -Raw
      $listingOk = $listingText.Contains(".text") -and
                   $listingText.Contains(".rdata") -and
                   $listingText.Contains(".idata")
    }
    $listingResult = [pscustomobject]@{
      Name = "verify assembly listing contents"
      ExitCode = $(if ($listingOk) { 0 } else { 1 })
      Seconds = 0.0
    }
    $results += $listingResult
    $listingLabel = if ($listingOk) { "[PASS]" } else { "[FAIL]" }
    Write-Host ($listingLabel + " assembly listing contents")
    Write-LogLine ($listingLabel + " assembly listing contents")
  }

  if (-not $SkipRepros) {
    $repros = @(
      "tests\psprites_repro.ml",
      "tests\psprite_action_repro.ml"
    )

    foreach ($rel in $repros) {
      $src = Join-Path $Root $rel
      $stem = [System.IO.Path]::GetFileNameWithoutExtension($src)
      $exe = Join-Path $script:ResolvedArtifactsDir ($stem + ".exe")

      $compileArgs = @($src, $exe, "-I", $Root) + $effectiveCompilerArgs
      $results += Invoke-NativeStep ("compile " + $stem) $Compiler $compileArgs
      if ($results[-1].ExitCode -ne 0) { continue }

      $results += Invoke-NativeStep ("run " + $stem) $exe @()
    }
  }
} finally {
  $overallTimer.Stop()
  Remove-TestArtifacts
}

$failed = @($results | Where-Object { $_.ExitCode -ne 0 })

Write-Host ""
Write-Host "== Summary =="
foreach ($result in $results) {
  Write-Host ("{0}: exit={1} time={2:n3}s" -f $result.Name, $result.ExitCode, $result.Seconds)
}
Write-Host ("Total time: {0:n3}s" -f $overallTimer.Elapsed.TotalSeconds)
Write-Host ("Log: " + $script:ResolvedLogPath)

Write-LogLine ""
Write-LogLine "== Summary =="
foreach ($result in $results) {
  Write-LogLine ("{0}: exit={1} time={2:n3}s" -f $result.Name, $result.ExitCode, $result.Seconds)
}
Write-LogLine ("Total time: {0:n3}s" -f $overallTimer.Elapsed.TotalSeconds)

if ($failed.Count -gt 0) {
  Write-Host ("FAILED steps: " + $failed.Count)
  exit 1
}

Write-Host "OK"
exit 0
