namespace Leasora.Api.Models;

public class FinanceOffer
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid FinanceRequestId { get; set; }
    public FinanceRequest FinanceRequest { get; set; } = null!;
    public Guid FinanceCompanyId { get; set; }
    public FinanceCompany FinanceCompany { get; set; } = null!;
    public string OfficerUserId { get; set; } = string.Empty;
    public FinanceOfficerProfile OfficerProfile { get; set; } = null!;
    public decimal PrincipalLkr { get; set; }
    public decimal AnnualInterestRate { get; set; }
    public int DurationMonths { get; set; }
    public decimal UpfrontFeeLkr { get; set; }
    public decimal MonthlyPaymentLkr { get; set; }
    public decimal FinalPaymentLkr { get; set; }
    public decimal TotalPaymentLkr { get; set; }
    public FinanceOfferStatus Status { get; set; } = FinanceOfferStatus.Pending;
    public DateTimeOffset? RespondedAtUtc { get; set; }
    public DateTimeOffset CreatedAtUtc { get; set; } = DateTimeOffset.UtcNow;
}
