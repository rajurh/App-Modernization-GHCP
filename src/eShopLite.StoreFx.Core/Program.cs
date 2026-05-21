
using eShopLite.StoreFx.Core.Data;
using eShopLite.StoreFx.Core.Services;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddSystemWebAdapters();
builder.Services.AddHttpForwarder();

// Add services to the container.
builder.Services.AddControllersWithViews();
builder.Services.AddRazorPages();
builder.Services.AddServerSideBlazor();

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
