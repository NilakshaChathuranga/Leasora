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
                int? page,
                int? pageSize,
                LeasoraDbContext db,
                CancellationToken cancellationToken) =>
            {
                if (page is < 1 || pageSize is < 1 or > 100 ||
                    (page.HasValue && !pageSize.HasValue) ||
                    page is > 1000000)
                {
                    return Results.BadRequest();
                }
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

                var types = pageSize.HasValue
                    ? await db.Vehicles.AsNoTracking()
                        .Where(vehicle => vehicle.IsPublished)
                        .Select(vehicle => vehicle.Type)
                        .Distinct().OrderBy(value => value)
                        .ToListAsync(cancellationToken)
                    : null;
                var ordered = query
                    .OrderBy(vehicle => vehicle.Name)
                    .ThenBy(vehicle => vehicle.Id);
                IQueryable<Vehicle> results = ordered;
                if (pageSize is int size)
                {
                    results = results.Skip(((page ?? 1) - 1) * size).Take(size + 1);
                }
                var vehicles = await results.ToListAsync(cancellationToken);
                var hasMore = pageSize.HasValue && vehicles.Count > pageSize.Value;
                if (hasMore) vehicles.RemoveAt(vehicles.Count - 1);

                var listings = vehicles.Select(vehicle =>
                    new VehicleListing(
                        vehicle.Id.ToString(),
                        vehicle.Name,
                        vehicle.Type,
                        vehicle.Year,
                        vehicle.PriceLkr,
                        vehicle.Location,
                        $"{vehicle.MileageKm.ToString("N0", CultureInfo.InvariantCulture)} km"));

                if (pageSize.HasValue)
                {
                    return Results.Ok(new { items = listings, hasMore, types });
                }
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
