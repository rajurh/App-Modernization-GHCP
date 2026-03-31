using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using eShopLite.StoreFx.Data;
using eShopLite.StoreFx.Services;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddControllersWithViews();

// Register application dependencies (migrated from Autofac)
// Get connection string from configuration
var connectionString = builder.Configuration.GetConnectionString("StoreDbContext");

// Register application dependencies
builder.Services.AddScoped<IStoreDbContext>(provider =>
{
    var context = new StoreDbContext();
    // EF6 DbContext uses connection string from app.config/web.config by default,
    // but we've moved it to appsettings.json, so it should work with the name "StoreDbContext"
    return context;
});
//builder.Services.AddScoped<IStoreDbContext, StoreDbContext>();
builder.Services.AddScoped<IStoreService, StoreService>();

var app = builder.Build();

// Configure the HTTP request pipeline
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();

app.UseAuthorization();

// Configure routes (migrated from RouteConfig.RegisterRoutes)
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();
