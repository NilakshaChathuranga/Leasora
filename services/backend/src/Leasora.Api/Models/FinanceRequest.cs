using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace Leasora.Api.Models;

public class FinanceRequest
{
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public string CustomerId { get; set; } = string.Empty;

    [Required]
    [MaxLength(160)]
    public string FinanceNeed { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string Location { get; set; } = string.Empty;

    [Precision(18, 2)]
    public decimal AmountLkr { get; set; }

    [Precision(18, 2)]
    public decimal MonthlyPaymentLkr { get; set; }

    public FinanceRequestStatus Status { get; set; }
        = FinanceRequestStatus.Submitted;

    public DateTimeOffset CreatedAtUtc { get; set; }
        = DateTimeOffset.UtcNow;
}

public enum FinanceRequestStatus
{
    Submitted,
    UnderReview,
    Closed,
    Cancelled
}