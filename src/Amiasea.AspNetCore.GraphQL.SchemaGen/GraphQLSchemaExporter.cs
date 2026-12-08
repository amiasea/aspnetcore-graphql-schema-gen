using HotChocolate.Execution;

namespace Amiasea.AspNetCore.GraphQL.SchemaGen;

public sealed class GraphQLSchemaExporter(
    GraphQLSchemaCatalog catalog,
    IRequestExecutorProvider provider)
{
    public async Task ExportAsync(string outputDirectory)
    {
        Directory.CreateDirectory(outputDirectory);

        foreach (var schemaName in catalog.GetSchemaNames())
        {
            var executor = await provider.GetExecutorAsync(schemaName);

            var outputPath = System.IO.Path.Combine(
                outputDirectory,
                $"{schemaName}.graphql");

            await File.WriteAllTextAsync(
                outputPath,
                executor.Schema.ToString());
        }
    }
}