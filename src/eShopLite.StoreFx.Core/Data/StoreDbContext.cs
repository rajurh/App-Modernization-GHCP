using System.Collections.Generic;
using System.Data.Entity;
using System.Data.Entity.ModelConfiguration.Conventions;

using eShopLite.StoreFx.Core.Models;

namespace eShopLite.StoreFx.Core.Data
{
    public interface IStoreDbContext
    {
        DbSet<Product> Products { get; set; }
        DbSet<StoreInfo> Stores { get; set; }
        int SaveChanges();
    }

    public class StoreDbContext : DbContext, IStoreDbContext
    {
        public StoreDbContext(string connectionString) : base(connectionString)
        {
            // Note: Database.SetInitializer is not called here for .NET Core
            // Database seeding will be handled via EF Core migrations or manual seeding logic
        }

        public DbSet<Product> Products { get; set; } = null!;
        public DbSet<StoreInfo> Stores { get; set; } = null!;

        protected override void OnModelCreating(DbModelBuilder modelBuilder)
        {
            modelBuilder.Conventions.Remove<PluralizingTableNameConvention>();
        }

        // Seed method for manual database initialization
        // Call this explicitly after creating the context if database needs seeding
        public void SeedDatabase()
        {
            var products = new List<Product>
            {
                new Product { Id = 1, Name = "Solar Powered Flashlight", Description = "A fantastic product for outdoor enthusiasts", Price = 19.99m, ImageUrl = "product1.png" },
                new Product { Id = 2, Name = "Hiking Poles", Description = "Ideal for camping and hiking trips", Price = 24.99m, ImageUrl = "product2.png" },
                new Product { Id = 3, Name = "Outdoor Rain Jacket", Description = "This product will keep you warm and dry in all weathers", Price = 49.99m, ImageUrl = "product3.png" },
                new Product { Id = 4, Name = "Survival Kit", Description = "A must-have for any outdoor adventurer", Price = 99.99m, ImageUrl = "product4.png" },
                new Product { Id = 5, Name = "Outdoor Backpack", Description = "This backpack is perfect for carrying all your outdoor essentials", Price = 39.99m, ImageUrl = "product5.png" },
                new Product { Id = 6, Name = "Camping Cookware", Description = "This cookware set is ideal for cooking outdoors", Price = 29.99m, ImageUrl = "product6.png" },
                new Product { Id = 7, Name = "Camping Stove", Description = "This stove is perfect for cooking outdoors", Price = 49.99m, ImageUrl = "product7.png" },
                new Product { Id = 8, Name = "Camping Lantern", Description = "This lantern is perfect for lighting up your campsite", Price = 19.99m, ImageUrl = "product8.png" },
                new Product { Id = 9, Name = "Camping Tent", Description = "This tent is perfect for camping trips", Price = 99.99m, ImageUrl = "product9.png" },
            };

            products.ForEach(p => Products.Add(p));

            var stores = new List<StoreInfo>()
            {
                new StoreInfo { Id = 1, Name = "Seattle Store", City = "Seattle", State = "WA", Hours = "Mon-Sat 9am-9pm" },
                new StoreInfo { Id = 2, Name = "Portland Store", City = "Portland", State = "OR", Hours = "Mon-Sat 10am-8pm" },
            };

            stores.ForEach(s => Stores.Add(s));

            SaveChanges();
        }
    }
}
