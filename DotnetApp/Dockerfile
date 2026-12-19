# ==========================================
# Stage 1: Build ASP.NET Core application
# ==========================================

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build

WORKDIR /src

# Copy .NET project definition
COPY DotnetApp.csproj ./

# Copy requirements checklist
COPY requirements.txt ./

# Restore NuGet dependencies
RUN dotnet restore DotnetApp.csproj

# Copy remaining application files
COPY . .

# Publish application
RUN dotnet publish DotnetApp.csproj \
    -c Release \
    -o /app/publish \
    --no-restore


# ==========================================
# Stage 2: Runtime
# ==========================================

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime

WORKDIR /app

# Copy published application
COPY --from=build /app/publish .

# Configure application port
ENV ASPNETCORE_URLS=http://+:8080

EXPOSE 8080

# Start ASP.NET Core application
ENTRYPOINT ["dotnet", "DotnetApp.dll"]
