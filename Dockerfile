# Stage 1: Build
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy project file and restore dependencies
COPY ["src/eShopLite.StoreFx/eShopLite.StoreFx.csproj", "eShopLite.StoreFx/"]
RUN dotnet restore "eShopLite.StoreFx/eShopLite.StoreFx.csproj"

# Copy all source files and build
COPY src/eShopLite.StoreFx/. eShopLite.StoreFx/
WORKDIR "/src/eShopLite.StoreFx"
RUN dotnet build "eShopLite.StoreFx.csproj" -c Release -o /app/build

# Stage 2: Publish
FROM build AS publish
RUN dotnet publish "eShopLite.StoreFx.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Stage 3: Runtime
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
EXPOSE 8080
EXPOSE 8081

# Copy published application
COPY --from=publish /app/publish .

# Set environment variables for ASP.NET Core
ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production

ENTRYPOINT ["dotnet", "eShopLite.StoreFx.dll"]
