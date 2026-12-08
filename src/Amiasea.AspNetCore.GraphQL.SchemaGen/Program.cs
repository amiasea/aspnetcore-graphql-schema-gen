using Wolverine;
using Amiasea.AspNetCore.GraphQL.SchemaGen;

if (args.Length == 0)
{
    throw new ArgumentException("Usage: SchemaGen <output-directory>");
}

var outputDirectory = args[0];

var builder = WebApplication.CreateBuilder(args);

builder.Host.UseWolverine();

builder.Services.AddSingleton<GraphQLSchemaExporter>();
builder.Services.AddSingleton<GraphQLSchemaCatalog>();

var app = builder.Build();

var exporter = app.Services.GetRequiredService<GraphQLSchemaExporter>();

await exporter.ExportAsync(outputDirectory);