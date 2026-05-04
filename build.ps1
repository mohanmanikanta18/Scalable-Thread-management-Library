param()

$compiler = Get-Command gcc -ErrorAction SilentlyContinue
if (-not $compiler) {
    $compiler = Get-Command clang -ErrorAction SilentlyContinue
}

if (-not $compiler) {
    Write-Error "No GCC-compatible compiler found on PATH. Install GCC/Clang or use WSL for the native build."
    exit 1
}

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$srcDir = Join-Path $root "src"
$testDir = Join-Path $root "test"
$objDir = Join-Path $root "obj"
$binDir = Join-Path $root "bin"
$includeDir = Join-Path $root "include"

New-Item -ItemType Directory -Force -Path $objDir | Out-Null
New-Item -ItemType Directory -Force -Path $binDir | Out-Null

$cflags = @("-Wall", "-Wextra", "-O3", "-I$includeDir", "-pthread")
$objects = @()

Get-ChildItem -Path $srcDir -Filter *.c | Sort-Object Name | ForEach-Object {
    $objectPath = Join-Path $objDir ($_.BaseName + ".o")
    & $compiler.Source @cflags -c $_.FullName -o $objectPath
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
    $objects += $objectPath
}

$targets = @(
    @{ Name = "main"; Entry = (Join-Path $testDir "main.c") },
    @{ Name = "stress_test"; Entry = (Join-Path $testDir "stress_test.c") }
)

foreach ($target in $targets) {
    $outputName = if ($env:OS -eq "Windows_NT") { "$($target.Name).exe" } else { $target.Name }
    $outputPath = Join-Path $binDir $outputName
    & $compiler.Source @cflags @objects $target.Entry -o $outputPath
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

Write-Host "Build complete. Binaries are available in $binDir."
