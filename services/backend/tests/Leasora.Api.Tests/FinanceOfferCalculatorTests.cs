using Leasora.Api.Models;

static void Equal(decimal expected, decimal actual)
{
    if (expected != actual)
        throw new Exception($"Expected {expected}, received {actual}.");
}

var zero = FinanceOfferCalculator.Calculate(100m, 0m, 3, 5m);
Equal(33.33m, zero.MonthlyPayment);
Equal(33.34m, zero.FinalPayment);
Equal(105m, zero.TotalPayment);
var interest = FinanceOfferCalculator.Calculate(1000m, 12m, 2, 10m);
Equal(507.51m, interest.MonthlyPayment);
Equal(507.51m, interest.FinalPayment);
Equal(1025.02m, interest.TotalPayment);
var single = FinanceOfferCalculator.Calculate(1000m, 12m, 1, 0m);
Equal(1010m, single.FinalPayment);
Equal(1010m, single.TotalPayment);
foreach (var terms in new[] { (0m, 12m, 1), (100m, -1m, 1), (100m, 101m, 1), (100m, 12m, 0), (100m, 12m, 361) })
{
    try
    {
        FinanceOfferCalculator.Calculate(terms.Item1, terms.Item2, terms.Item3, 0m);
    }
    catch (ArgumentOutOfRangeException) { continue; }
    throw new Exception("Invalid terms were accepted.");
}
try
{
    FinanceOfferCalculator.Calculate(5000000m, 100m, 360, 0m);
    throw new Exception("Unstable long-term schedule was accepted.");
}
catch (InvalidOperationException) { }

var ordinary = FinanceOfferCalculator.Calculate(5000000m, 12m, 60, 0m);
if (Math.Abs(ordinary.FinalPayment - ordinary.MonthlyPayment) > 0.60m)
    throw new Exception("Unexpected final adjustment.");
Equal(ordinary.MonthlyPayment * 59 + ordinary.FinalPayment, ordinary.TotalPayment);
Console.WriteLine("All repayment calculation checks passed.");