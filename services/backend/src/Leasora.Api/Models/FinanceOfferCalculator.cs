namespace Leasora.Api.Models;

public static class FinanceOfferCalculator
{
    public static (decimal MonthlyPayment, decimal FinalPayment, decimal TotalPayment) Calculate(
        decimal principal, decimal annualRate, int months, decimal fee)
    {
        if (principal <= 0 || annualRate < 0 || annualRate > 100 ||
            months is < 1 or > 360 || fee < 0)
            throw new ArgumentOutOfRangeException(nameof(principal), "Invalid offer terms.");

        var rate = annualRate / 1200m;
        decimal factor = 1, presentValue = 0;
        for (var month = 0; month < months; month++)
        {
            factor /= 1 + rate;
            presentValue += factor;
        }
        static decimal Money(decimal value) => decimal.Round(value, 2, MidpointRounding.AwayFromZero);
        var monthly = Money(principal / presentValue);
        var balance = principal;
        decimal paid = 0;
        for (var month = 1; month < months; month++)
        {
            balance += Money(balance * rate);
            if (monthly <= 0 || monthly >= balance)
                throw new InvalidOperationException("The terms cannot produce a stable repayment schedule.");
            var payment = monthly;
            balance -= payment;
            paid += payment;
        }
        var final = balance + Money(balance * rate);
        // A large final adjustment indicates that rounding made the schedule unstable.
        if (monthly <= 0 || final <= 0 || Math.Abs(final - monthly) > months * 0.01m)
            throw new InvalidOperationException("The terms cannot produce a stable repayment schedule.");
        return (monthly, final, paid + final + fee);
    }
}
