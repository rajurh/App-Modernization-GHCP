
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddSystemWebAdapters();
builder.Services.AddHttpForwarder();

// Add services to the container.
builder.Services.AddControllersWithViews();

// Register Entity Framework 6 DbContext
// Note: StoreDbContext will be migrated in subtask 04.02
// Note: IStoreDbContext and StoreDbContext interfaces/classes will be added when data layer is migrated
// builder.Services.AddScoped<IStoreDbContext, StoreDbContext>(serviceProvider =>
// {
//     var connectionString = builder.Configuration.GetConnectionString("StoreDbContext");
//     return new StoreDbContext(connectionString);
// });

// Register business services
// Note: IStoreService and StoreService will be migrated in subtask 04.03
// builder.Services.AddScoped<IStoreService, StoreService>();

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
