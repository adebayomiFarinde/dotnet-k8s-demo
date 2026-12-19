var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.MapGet("/", () => "Hello from ASP.NET Core running in Kubernetes! SEE YOU SOON!");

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
