# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy project file and restore dependencies
COPY ["src/eShopLite.StoreFx/eShopLite.StoreFx.csproj", "src/eShopLite.StoreFx/"]
RUN dotnet restore "src/eShopLite.StoreFx/eShopLite.StoreFx.csproj"

# Copy all source files and build
COPY . .
WORKDIR "/src/src/eShopLite.StoreFx"
RUN dotnet build "eShopLite.StoreFx.csproj" -c Release -o /app/build

# Publish stage
FROM build AS publish
RUN dotnet publish "eShopLite.StoreFx.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
EXPOSE 8080
EXPOSE 8081

# Copy published application
COPY --from=publish /app/publish .

# Set environment variables for Azure App Service
ENV ASPNETCORE_URLS=http://+:8080

ENTRYPOINT ["dotnet", "eShopLite.StoreFx.dll"]
