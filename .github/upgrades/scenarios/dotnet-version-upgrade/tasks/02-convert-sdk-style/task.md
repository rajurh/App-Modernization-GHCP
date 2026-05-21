# 02-convert-sdk-style: Convert project to SDK-style format

Convert eShopLite.StoreFx from legacy .csproj format to SDK-style on current .NET Framework 4.8 target. This structural change must complete before TFM upgrade to avoid conflating two different types of compilation errors.

Assessment shows the project uses old-style csproj with packages.config. SDK-style conversion will migrate packages.config to PackageReference and streamline the project file.

## Research Findings

**Project Information**:
- **Project**: `src\eShopLite.StoreFx\eShopLite.StoreFx.csproj`
- **Type**: ASP.NET MVC web application
- **Current Format**: Legacy (non-SDK-style) .csproj
- **Current TFM**: net48
- **Package Management**: packages.config (confirmed at `src\eShopLite.StoreFx\packages.config`)

**Conversion Approach**:
- Use `convert_project_to_sdk_style` tool (sequential, one project at time)
- Keep target framework at net48 (no TFM changes)
- Migrate packages.config → PackageReference automatically
- Validate build after conversion
- Remove packages.config file post-conversion

**Done when**: Project converted to SDK-style format, still targeting net48, solution builds successfully, all package references migrated to PackageReference format
