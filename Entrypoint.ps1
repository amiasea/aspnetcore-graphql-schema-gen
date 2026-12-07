$project = "src/Amiasea.AspNetCore.GraphQL.SchemaGen/Amiasea.AspNetCore.GraphQL.SchemaGen.csproj"
$nugetConfig = "/run/config/NuGet.Config"

if ([string]::IsNullOrWhiteSpace($env:CapabilityProjects)) {
    throw "CapabilityProjects must be supplied."
}

if ($args.Count -lt 1) {
    throw "Usage: SchemaGen <output-directory>"
}

$outputDirectory = $args[0]

dotnet restore $project `
    --configfile $nugetConfig `
    "-p:CapabilityProjects=$env:CapabilityProjects"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

dotnet build $project `
    --no-restore `
    "-p:CapabilityProjects=$env:CapabilityProjects"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

dotnet run --project $project --no-build --no-restore -- $outputDirectory
exit $LASTEXITCODE