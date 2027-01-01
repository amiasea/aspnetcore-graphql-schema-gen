# Stage 1: Source-only image (published to registry)
FROM mcr.microsoft.com/dotnet/sdk:11.0-resolute AS source

COPY NuGet.Config /root/.nuget/NuGet/NuGet.Config
WORKDIR /workspace

COPY src/Amiasea.AspNetCore.GraphQL.SchemaGen/ ./src/Amiasea.AspNetCore.GraphQL.SchemaGen/
COPY Entrypoint.ps1 ./

# Stage 2: Runnable image with entrypoint
FROM source AS runtime

COPY NuGet.Config /root/.nuget/NuGet/NuGet.Config
ENTRYPOINT ["pwsh", "./Entrypoint.ps1"]
