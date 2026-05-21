# 02-convert-sdk-style: Convert project to SDK-style format

Convert eShopLite.StoreFx from legacy .csproj format to SDK-style on current .NET Framework 4.8 target. This structural change must complete before TFM upgrade to avoid conflating two different types of compilation errors.

Assessment shows the project uses old-style csproj with packages.config. SDK-style conversion will migrate packages.config to PackageReference and streamline the project file.

**Done when**: Project converted to SDK-style format, still targeting net48, solution builds successfully, all package references migrated to PackageReference format
