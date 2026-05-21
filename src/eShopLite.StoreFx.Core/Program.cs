
using eShopLite.StoreFx.Core.Data;
using eShopLite.StoreFx.Core.Services;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddSystemWebAdapters();
builder.Services.AddHttpForwarder();

// Add services to the container.
builder.Services.AddControllersWithViews();
builder.Services.AddRazorPages();
builder.Services.AddServerSideBlazor();

// Register Entity Framework 6 DbContext with SQLite
// Connection string value is the .db filename; resolved to ContentRootPath at runtime
builder.Services.AddScoped<IStoreDbContext, StoreDbContext>(serviceProvider =>
{
    var dbFileName = builder.Configuration.GetConnectionString("StoreDbContext")
        ?? throw new InvalidOperationException("Connection string 'StoreDbContext' not found.");
    var dbPath = Path.Combine(builder.Environment.ContentRootPath, dbFileName);
    return new StoreDbContext(dbPath);
});

// Register business services
builder.Services.AddScoped<IStoreService, StoreService>();

var app = builder.Build();

// Ensure SQLite database exists and is seeded on startup
using (var scope = app.Services.CreateScope())
{
    var ctx = scope.ServiceProvider.GetRequiredService<IStoreDbContext>() as StoreDbContext;
    ctx?.EnsureCreated();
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

