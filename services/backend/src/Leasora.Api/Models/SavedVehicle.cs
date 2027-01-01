namespace Leasora.Api.Models;

public class SavedVehicle
{
    public string CustomerId { get; set; } = string.Empty;
    public ApplicationUser Customer { get; set; } = null!;

    public Guid VehicleId { get; set; }
    public Vehicle Vehicle { get; set; } = null!;

    public DateTimeOffset SavedAtUtc { get; set; } = DateTimeOffset.UtcNow;
}