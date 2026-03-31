using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Configuration;
using eShopLite.StoreFx.Data;
using eShopLite.StoreFx.Services;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddRazorPages();
builder.Services.AddServerSideBlazor();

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
builder.Services.AddScoped<IStoreService, StoreService>();

var app = builder.Build();

// Configure the HTTP request pipeline
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();

app.MapBlazorHub();
app.MapFallbackToPage("/_Host");

app.Run();
