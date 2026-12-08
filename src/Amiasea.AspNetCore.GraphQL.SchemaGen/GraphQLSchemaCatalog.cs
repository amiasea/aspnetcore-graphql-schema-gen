using HotChocolate.Execution.Configuration;
using Microsoft.Extensions.Options;

namespace Amiasea.AspNetCore.GraphQL.SchemaGen;

public sealed class GraphQLSchemaCatalog(IServiceProvider services)
{
    public IEnumerable<string> GetSchemaNames() =>
        services
            .GetServices<IConfigureOptions<RequestExecutorSetup>>()
            .OfType<ConfigureNamedOptions<RequestExecutorSetup>>()
            .Select(options => options.Name)
            .OfType<string>()
            .Distinct(StringComparer.Ordinal);
}