namespace Leasora.Api.Endpoints;

public static class VehicleEndpoints
{
    private static readonly VehicleListing[] Listings =
    [
        new("toyota-aqua-2021", "Toyota Aqua", "Hatchback", 2021, 8950000, "Colombo", "42,000 km"),
        new("honda-vezel-2020", "Honda Vezel", "SUV", 2020, 14250000, "Kandy", "58,000 km"),
        new("toyota-corolla-axio-2019", "Toyota Corolla Axio", "Sedan", 2019, 10800000, "Gampaha", "67,000 km"),
        new("suzuki-wagon-r-2022", "Suzuki Wagon R", "Hatchback", 2022, 7950000, "Colombo", "31,000 km"),
        new("toyota-kdh-2018", "Toyota KDH", "Van", 2018, 16900000, "Kurunegala", "92,000 km")
    ];

    public static IEndpointRouteBuilder MapVehicleEndpoints(
        this IEndpointRouteBuilder endpoints)
    {
        endpoints.MapGet("/api/vehicles", (string? q, string? type) =>
        {
            IEnumerable<VehicleListing> results = Listings;

            if (!string.IsNullOrWhiteSpace(type) &&
                !string.Equals(type, "All", StringComparison.OrdinalIgnoreCase))
            {
                results = results.Where(vehicle =>
                    string.Equals(vehicle.Type, type.Trim(), StringComparison.OrdinalIgnoreCase));
            }

            if (!string.IsNullOrWhiteSpace(q))
            {
                var query = q.Trim();
                results = results.Where(vehicle =>
                    vehicle.Name.Contains(query, StringComparison.OrdinalIgnoreCase) ||
                    vehicle.Location.Contains(query, StringComparison.OrdinalIgnoreCase));
            }

            return Results.Ok(results);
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
    int Price,
    string Location,
    string Mileage);