using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace Leasora.Api.Models;

public class Vehicle
{
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(160)]
    public string Name { get; set; } = string.Empty;

    [Required]
    [MaxLength(40)]
    public string Type { get; set; } = string.Empty;

    [Range(1900, 2100)]
    public int Year { get; set; }

    [Precision(18, 2)]
    [Range(0.01, 1_000_000_000)]
    public decimal PriceLkr { get; set; }

    [Required]
    [MaxLength(100)]
    public string Location { get; set; } = string.Empty;

    [Range(0, 1_000_000)]
    public int MileageKm { get; set; }

    public bool IsPublished { get; set; } = true;

    public DateTimeOffset CreatedAtUtc { get; set; } = DateTimeOffset.UtcNow;
}