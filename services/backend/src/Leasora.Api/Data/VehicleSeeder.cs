using Leasora.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace Leasora.Api.Data;

public static class VehicleSeeder
{
    public static async Task SeedAsync(LeasoraDbContext db)
    {
        if (await db.Vehicles.AnyAsync())
        {
            return;
        }

        db.Vehicles.AddRange(
            new Vehicle
            {
                Id = Guid.Parse("11111111-1111-1111-1111-111111111111"),
                Name = "Toyota Aqua",
                Type = "Hatchback",
                Year = 2021,
                PriceLkr = 8_950_000m,
                Location = "Colombo",
                MileageKm = 42_000
            },
            new Vehicle
            {
                Id = Guid.Parse("22222222-2222-2222-2222-222222222222"),
                Name = "Honda Vezel",
                Type = "SUV",
                Year = 2020,
                PriceLkr = 14_250_000m,
                Location = "Kandy",
                MileageKm = 58_000
            },
            new Vehicle
            {
                Id = Guid.Parse("33333333-3333-3333-3333-333333333333"),
                Name = "Toyota Corolla Axio",
                Type = "Sedan",
                Year = 2019,
                PriceLkr = 10_800_000m,
                Location = "Gampaha",
                MileageKm = 67_000
            },
            new Vehicle
            {
                Id = Guid.Parse("44444444-4444-4444-4444-444444444444"),
                Name = "Suzuki Wagon R",
                Type = "Hatchback",
                Year = 2022,
                PriceLkr = 7_950_000m,
                Location = "Colombo",
                MileageKm = 31_000
            },
            new Vehicle
            {
                Id = Guid.Parse("55555555-5555-5555-5555-555555555555"),
                Name = "Toyota KDH",
                Type = "Van",
                Year = 2018,
                PriceLkr = 16_900_000m,
                Location = "Kurunegala",
                MileageKm = 92_000
            });

        await db.SaveChangesAsync();
    }
}