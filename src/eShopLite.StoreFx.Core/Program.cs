
using eShopLite.StoreFx.Core.Data;
using eShopLite.StoreFx.Core.Services;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddSystemWebAdapters();
builder.Services.AddHttpForwarder();

// Add services to the container.
builder.Services.AddControllersWithViews();
builder.Services.AddRazorPages();
builder.Services.AddServerSideBlazor();

// Register EF Core DbContext with SQLite
var dbFileName = builder.Configuration.GetConnectionString("StoreDbContext")
    ?? throw new InvalidOperationException("Connection string 'StoreDbContext' not found.");
var dbPath = Path.Combine(builder.Environment.ContentRootPath, dbFileName);

builder.Services.AddDbContext<StoreDbContext>(options =>
    options.UseSqlite($"Data Source={dbPath}"));
builder.Services.AddScoped<IStoreDbContext>(sp => sp.GetRequiredService<StoreDbContext>());

// Register business services
builder.Services.AddScoped<IStoreService, StoreService>();

var app = builder.Build();

// Ensure SQLite database exists and is seeded on startup
using (var scope = app.Services.CreateScope())
{
    var ctx = scope.ServiceProvider.GetRequiredService<StoreDbContext>();
    ctx.EnsureCreated();
}

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();
app.UseAuthorization();
app.UseSystemWebAdapters();

app.MapControllers();
app.MapBlazorHub();
app.MapFallbackToPage("/_Host");

app.Run();

