using System.Globalization;
using Leasora.Api.Data;
using Leasora.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace Leasora.Api.Endpoints;

public static class VehicleEndpoints
{
    public static IEndpointRouteBuilder MapVehicleEndpoints(
        this IEndpointRouteBuilder endpoints)
    {
        endpoints.MapGet(
            "/api/vehicles",
            async (
                string? q,
                string? type,
                LeasoraDbContext db,
                CancellationToken cancellationToken) =>
            {
                var query = db.Vehicles
                    .AsNoTracking()
                    .Where(vehicle => vehicle.IsPublished);

                if (!string.IsNullOrWhiteSpace(type) &&
                    !string.Equals(
                        type,
                        "All",
                        StringComparison.OrdinalIgnoreCase))
                {
                    var vehicleType = type.Trim();
                    query = query.Where(vehicle =>
                        EF.Functions.ILike(vehicle.Type, vehicleType));
                }

                if (!string.IsNullOrWhiteSpace(q))
                {
                    var search = $"%{q.Trim()}%";
                    query = query.Where(vehicle =>
                        EF.Functions.ILike(vehicle.Name, search) ||
                        EF.Functions.ILike(vehicle.Location, search));
                }

                var vehicles = await query
                    .OrderBy(vehicle => vehicle.Name)
                    .ToListAsync(cancellationToken);

                var listings = vehicles.Select(vehicle =>
                    new VehicleListing(
                        vehicle.Id.ToString(),
                        vehicle.Name,
                        vehicle.Type,
                        vehicle.Year,
                        vehicle.PriceLkr,
                        vehicle.Location,
                        $"{vehicle.MileageKm.ToString("N0", CultureInfo.InvariantCulture)} km"));

                return Results.Ok(listings);
            })
            .WithName("GetVehicles")
            .WithTags("Vehicles");

        return endpoints;
    }
}

public sealed record VehicleListing(
    string Id,
    string Name,
    string Type,
    int Year,
    decimal Price,
    string Location,
    string Mileage);