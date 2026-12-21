var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.MapGet("/", () => "This is an Automated CICD for .Net Application API. Now we have added helm to manage the charts with some cleanups");

app.MapGet("/api/hello", () => new
{
    message = "Hello from the .NET API!",
    status = "success"
});

app.MapGet("/health", () => new
{
    status = "healthy"
});

app.Run();

public partial class Program { }
