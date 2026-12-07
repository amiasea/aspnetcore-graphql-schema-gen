$project = "src/Amiasea.AspNetCore.GraphQL.SchemaGen/Amiasea.AspNetCore.GraphQL.SchemaGen.csproj"
$nugetConfig = "/run/config/NuGet.Config"
$artifactsPath = "/tmp/artifacts"

if ([string]::IsNullOrWhiteSpace($env:CapabilityProjects)) {
    throw "CapabilityProjects must be supplied."
}

if ($args.Count -lt 1) {
    throw "Usage: SchemaGen <output-directory>"
}

$outputDirectory = $args[0]

dotnet restore $project `
    --configfile $nugetConfig `
    "-p:CapabilityProjects=$env:CapabilityProjects" `
    "-p:UseArtifactsOutput=true" `
    "-p:ArtifactsPath=$artifactsPath"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

dotnet build $project `
    --no-restore `
    "-p:CapabilityProjects=$env:CapabilityProjects" `
    "-p:UseArtifactsOutput=true" `
    "-p:ArtifactsPath=$artifactsPath"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

dotnet run --project $project `
    --no-build `
    --no-restore `
    "-p:CapabilityProjects=$env:CapabilityProjects" `
    "-p:UseArtifactsOutput=true" `
    "-p:ArtifactsPath=$artifactsPath" `
    -- $outputDirectory
exit $LASTEXITCODE
