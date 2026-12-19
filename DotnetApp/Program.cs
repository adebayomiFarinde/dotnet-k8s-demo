var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.MapGet("/", () => "This is an Automated CICD for .Net Application API");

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
