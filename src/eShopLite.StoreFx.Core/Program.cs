
using eShopLite.StoreFx.Core.Data;
using eShopLite.StoreFx.Core.Services;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddSystemWebAdapters();
builder.Services.AddHttpForwarder();

// Add services to the container.
builder.Services.AddControllersWithViews();

// Register Entity Framework 6 DbContext
builder.Services.AddScoped<IStoreDbContext, StoreDbContext>(serviceProvider =>
{
    var connectionString = builder.Configuration.GetConnectionString("StoreDbContext") 
        ?? throw new InvalidOperationException("Connection string 'StoreDbContext' not found.");
    return new StoreDbContext(connectionString);
});

// Register business services
builder.Services.AddScoped<IStoreService, StoreService>();

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();
app.UseAuthorization();
app.UseSystemWebAdapters();

app.MapDefaultControllerRoute();
app.MapForwarder("/{**catch-all}", app.Configuration["ProxyTo"]!).Add(static builder => ((RouteEndpointBuilder)builder).Order = int.MaxValue);

app.Run();
