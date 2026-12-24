using System.ComponentModel.DataAnnotations;

namespace Leasora.Api.Contracts.Finance;

public class CreateFinanceRequest
{
    [Required]
    [MaxLength(160)]
    public string FinanceNeed { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string Location { get; set; } = string.Empty;

    [Range(typeof(decimal), "0.01", "1000000000")]
    public decimal AmountLkr { get; set; }

    [Range(typeof(decimal), "0.01", "1000000000")]
    public decimal MonthlyPaymentLkr { get; set; }
}