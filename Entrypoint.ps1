$ErrorActionPreference = "Stop"

$project = "src/Amiasea.AspNetCore.GraphQL.SchemaGen/Amiasea.AspNetCore.GraphQL.SchemaGen.csproj"
$nugetConfig = "/run/config/NuGet.Config"
$artifactsPath = "/tmp/artifacts"

Write-Host "=== SchemaGen Entrypoint Starting ==="
Write-Host "Working Directory: $(Get-Location)"
Write-Host "CapabilityProjects: '$env:CapabilityProjects'"
Write-Host "Args Count: $($args.Count) | Args: $($args -join ', ')"
Write-Host "NuGet Config Exists: $(Test-Path $nugetConfig)"

if ([string]::IsNullOrWhiteSpace($env:CapabilityProjects)) {
    throw "CapabilityProjects must be supplied."
}
$escapedCapabilityProjects = $env:CapabilityProjects -replace ';', '%3B'

if ($args.Count -lt 1) {
    throw "Usage: SchemaGen <output-directory>"
}

$outputDirectory = $args[0]
Write-Host "Output Directory: '$outputDirectory' (Exists: $(Test-Path $outputDirectory))"

Write-Host "=== Step 1: dotnet restore ==="
dotnet restore $project `
    --configfile $nugetConfig `
    "-p:CapabilityProjects=$escapedCapabilityProjects" `
    "-p:UseArtifactsOutput=true" `
    "-p:ArtifactsPath=$artifactsPath"
Write-Host "dotnet restore exit code: $LASTEXITCODE"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "=== Step 2: dotnet build ==="
dotnet build $project `
    --no-restore `
    "-p:CapabilityProjects=$escapedCapabilityProjects" `
    "-p:UseArtifactsOutput=true" `
    "-p:ArtifactsPath=$artifactsPath"
Write-Host "dotnet build exit code: $LASTEXITCODE"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "=== Step 3: Checking built artifacts ==="
if (Test-Path $artifactsPath) {
    Get-ChildItem -Path $artifactsPath -Recurse -Filter "*.dll" | ForEach-Object { Write-Host "  Artifact DLL: $($_.FullName)" }
} else {
    Write-Host "  Artifacts path '$artifactsPath' does not exist; checking project bin/"
    Get-ChildItem -Path "src/Amiasea.AspNetCore.GraphQL.SchemaGen/bin" -Recurse -Filter "*.dll" | ForEach-Object { Write-Host "  Bin DLL: $($_.FullName)" }
}

Write-Host "=== Step 4: dotnet run ==="
dotnet run --project $project `
    --no-build `
    --no-restore `
    "-p:CapabilityProjects=$escapedCapabilityProjects" `
    "-p:UseArtifactsOutput=true" `
    "-p:ArtifactsPath=$artifactsPath" `
    -- $outputDirectory
$runExitCode = $LASTEXITCODE
Write-Host "dotnet run exit code: $runExitCode"

Write-Host "=== Step 5: Checking output directory '$outputDirectory' ==="
if (Test-Path $outputDirectory) {
    $files = Get-ChildItem -Path $outputDirectory
    Write-Host "Files in '$outputDirectory': $($files.Count)"
    $files | ForEach-Object { Write-Host "  - $($_.Name) ($($_.Length) bytes)" }
} else {
    Write-Host "Output directory '$outputDirectory' does not exist!"
}

exit $runExitCode
