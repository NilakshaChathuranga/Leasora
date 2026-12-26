using System.ComponentModel.DataAnnotations;

namespace Leasora.Api.Contracts.Finance;

public class CreateFinanceOffer
{
    [Required]
    public decimal? AnnualInterestRate { get; set; }
    [Required]
    public int? DurationMonths { get; set; }
    [Required]
    public decimal? UpfrontFeeLkr { get; set; }
}