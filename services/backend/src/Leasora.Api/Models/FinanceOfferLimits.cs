namespace Leasora.Api.Models;

public class FinanceOfferLimits
{
    public decimal MaxAnnualInterestRate { get; set; }
    public int MaxDurationMonths { get; set; }
    public decimal MaxUpfrontFeeLkr { get; set; }
}