using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Leasora.Api.Data;
using Leasora.Api.Models;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace Leasora.Api.Endpoints;

public static class SavedVehicleEndpoints
{
    public static IEndpointRouteBuilder MapSavedVehicleEndpoints(
        this IEndpointRouteBuilder endpoints)
    {
        var group = endpoints.MapGroup("/api/saved-vehicles")
            .RequireAuthorization(policy =>
                policy.RequireRole(ApplicationRoles.Customer))
            .WithTags("Saved Vehicles");

        group.MapGet("/", GetMineAsync);
        group.MapPut("/{vehicleId:guid}", SaveAsync);
        group.MapDelete("/{vehicleId:guid}", RemoveAsync);

        return endpoints;
    }

    private static string? GetCustomerId(ClaimsPrincipal user) =>
        user.FindFirstValue(ClaimTypes.NameIdentifier)
        ?? user.FindFirstValue(JwtRegisteredClaimNames.Sub);

    private static async Task<IResult> GetMineAsync(
        ClaimsPrincipal user,
        LeasoraDbContext db,
        CancellationToken cancellationToken)
    {
        var customerId = GetCustomerId(user);

        if (string.IsNullOrWhiteSpace(customerId))
            return Results.Unauthorized();

        var saved = await db.SavedVehicles
            .AsNoTracking()
            .Where(x => x.CustomerId == customerId &&
                        x.Vehicle.IsPublished)
            .OrderByDescending(x => x.SavedAtUtc)
            .Select(x => new
            {
                x.VehicleId,
                x.SavedAtUtc
            })
            .ToListAsync(cancellationToken);

        return Results.Ok(saved);
    }

    private static async Task<IResult> SaveAsync(
        Guid vehicleId,
        ClaimsPrincipal user,
        LeasoraDbContext db,
        CancellationToken cancellationToken)
    {
        var customerId = GetCustomerId(user);

        if (string.IsNullOrWhiteSpace(customerId))
            return Results.Unauthorized();

        var exists = await db.Vehicles.AnyAsync(
            x => x.Id == vehicleId && x.IsPublished,
            cancellationToken);

        if (!exists)
            return Results.NotFound();

        var alreadySaved = await db.SavedVehicles.AnyAsync(
            x => x.CustomerId == customerId &&
                 x.VehicleId == vehicleId,
            cancellationToken);

        if (alreadySaved)
            return Results.NoContent();

        db.SavedVehicles.Add(new SavedVehicle
        {
            CustomerId = customerId,
            VehicleId = vehicleId
        });

        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException ex) when (
            ex.InnerException is PostgresException
            {
                SqlState: PostgresErrorCodes.UniqueViolation,
                ConstraintName: "PK_SavedVehicles"
            })
        {
            // A concurrent request already saved this vehicle.
        }

        return Results.NoContent();
    }

    private static async Task<IResult> RemoveAsync(
        Guid vehicleId,
        ClaimsPrincipal user,
        LeasoraDbContext db,
        CancellationToken cancellationToken)
    {
        var customerId = GetCustomerId(user);

        if (string.IsNullOrWhiteSpace(customerId))
            return Results.Unauthorized();

        await db.SavedVehicles
            .Where(x => x.CustomerId == customerId &&
                        x.VehicleId == vehicleId)
            .ExecuteDeleteAsync(cancellationToken);

        return Results.NoContent();
    }
}