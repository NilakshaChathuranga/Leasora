using System.ComponentModel.DataAnnotations;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Leasora.Api.Contracts.Finance;
using Leasora.Api.Data;
using Leasora.Api.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Npgsql;

namespace Leasora.Api.Endpoints;

public static class FinanceOfferEndpoints
{
    public static IEndpointRouteBuilder MapFinanceOfferEndpoints(this IEndpointRouteBuilder endpoints)
    {
        var group = endpoints.MapGroup("/api/finance-officer/finance-requests")
            .RequireAuthorization(policy => policy.RequireRole(ApplicationRoles.FinanceOfficer))
            .WithTags("Finance Offers");
        group.MapGet("/offer-limits", (IOptions<FinanceOfferLimits> limits) => Results.Ok(limits.Value));
        group.MapGet("/{id:guid}", GetDetailsAsync);
        group.MapPost("/{id:guid}/offers", CreateAsync);
        endpoints.MapGet("/api/customer/finance-offers", GetMineAsync)
    .RequireAuthorization(policy =>
        policy.RequireRole(ApplicationRoles.Customer))
    .WithTags("Finance Offers");
        var customerOffers = endpoints.MapGroup("/api/customer/finance-offers")
            .RequireAuthorization(policy => policy.RequireRole(ApplicationRoles.Customer))
            .WithTags("Finance Offers");
        customerOffers.MapPost("/{id:guid}/accept",
            (Guid id, ClaimsPrincipal user, LeasoraDbContext db, CancellationToken ct) =>
                RespondAsync(id, FinanceOfferStatus.Accepted, user, db, ct));
        customerOffers.MapPost("/{id:guid}/reject",
            (Guid id, ClaimsPrincipal user, LeasoraDbContext db, CancellationToken ct) =>
                RespondAsync(id, FinanceOfferStatus.Rejected, user, db, ct));
        return endpoints;
    }

    private static string? OfficerId(ClaimsPrincipal user) =>
        user.FindFirstValue(ClaimTypes.NameIdentifier) ?? user.FindFirstValue(JwtRegisteredClaimNames.Sub);

    private static IQueryable<FinanceRequest> EligibleRequests(LeasoraDbContext db, string officerId) =>
        db.FinanceRequests.Where(request => db.OfficerServiceDistricts.Any(service =>
            service.OfficerUserId == officerId &&
            service.District.Name.ToUpper() == request.Location.Trim().ToUpper()));

    private static async Task<IResult> GetDetailsAsync(Guid id, ClaimsPrincipal user,
        LeasoraDbContext db, CancellationToken cancellationToken)
    {
        var officerId = OfficerId(user);
        if (string.IsNullOrWhiteSpace(officerId)) return Results.Unauthorized();
        var profile = await db.FinanceOfficerProfiles.AsNoTracking().SingleOrDefaultAsync(
            p => p.UserId == officerId && p.VerificationStatus == OfficerVerificationStatus.Approved,
            cancellationToken);
        if (profile is null)
            return Results.Forbid();

        var detail = await EligibleRequests(db, officerId).AsNoTracking()
            .Where(r => r.Id == id)
            .Select(r => new { r.Id, r.FinanceNeed, r.Location, r.AmountLkr, r.MonthlyPaymentLkr, r.Status, r.CreatedAtUtc })
            .SingleOrDefaultAsync(cancellationToken);
        if (detail is null) return Results.NotFound();
        var offerStatus = await db.FinanceOffers.AsNoTracking()
            .Where(o => o.FinanceRequestId == id && o.FinanceCompanyId == profile.FinanceCompanyId)
            .Select(o => (FinanceOfferStatus?)o.Status)
            .SingleOrDefaultAsync(cancellationToken);
        return Results.Ok(new
        {
            detail.Id, detail.FinanceNeed, detail.Location, detail.AmountLkr,
            detail.MonthlyPaymentLkr, detail.Status, detail.CreatedAtUtc, OfferStatus = offerStatus
        });
    }

    private static async Task<IResult> CreateAsync(Guid id, CreateFinanceOffer input,
        ClaimsPrincipal user, LeasoraDbContext db, IOptions<FinanceOfferLimits> limits, CancellationToken cancellationToken)
    {
        var officerId = OfficerId(user);
        if (string.IsNullOrWhiteSpace(officerId)) return Results.Unauthorized();
        var errors = new List<ValidationResult>();
        if (!Validator.TryValidateObject(input, new ValidationContext(input), errors, true))
            return Results.BadRequest(new { messages = errors.Select(e => e.ErrorMessage) });
        var rate = input.AnnualInterestRate!.Value;
        var months = input.DurationMonths!.Value;
        var fee = input.UpfrontFeeLkr!.Value;
        var policy = limits.Value;
        if (rate < 0 || rate > policy.MaxAnnualInterestRate ||
            months < 1 || months > policy.MaxDurationMonths ||
            fee < 0 || fee > policy.MaxUpfrontFeeLkr)
            return Results.BadRequest(new { message = "Offer terms are outside the permitted limits." });
        if (decimal.Round(rate, 4) != rate || decimal.Round(fee, 2) != fee)
            return Results.BadRequest(new { message = "Use at most four decimal places for the rate and two for fees." });

        var profile = await db.FinanceOfficerProfiles.AsNoTracking()
            .SingleOrDefaultAsync(p => p.UserId == officerId &&
                p.VerificationStatus == OfficerVerificationStatus.Approved, cancellationToken);
        if (profile is null) return Results.Forbid();
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        await db.FinanceRequests
            .FromSqlInterpolated($"""SELECT * FROM "FinanceRequests" WHERE "Id" = {id} FOR UPDATE""")
            .AsNoTracking().ToListAsync(cancellationToken);
        var request = await EligibleRequests(db, officerId).AsNoTracking()
            .SingleOrDefaultAsync(r => r.Id == id, cancellationToken);
        if (request is null) return Results.NotFound();
        if (request.Status != FinanceRequestStatus.Submitted && request.Status != FinanceRequestStatus.UnderReview)
            return Results.Conflict(new { message = "This request is no longer open." });
        if (await db.FinanceOffers.AnyAsync(o => o.FinanceRequestId == id &&
            o.FinanceCompanyId == profile.FinanceCompanyId, cancellationToken))
            return Results.Conflict(new { message = "Your company has already submitted an offer." });

        if (request.AmountLkr <= 0)
            return Results.Conflict(new { message = "The request amount is invalid." });
        var principal = request.AmountLkr;
        (decimal MonthlyPayment, decimal FinalPayment, decimal TotalPayment) payments;
        try
        {
            payments = FinanceOfferCalculator.Calculate(principal, rate, months, fee);
        }
        catch (InvalidOperationException)
        {
            return Results.BadRequest(new { message = "These terms cannot produce a stable repayment schedule. Adjust the rate or duration." });
        }
        var offer = new FinanceOffer
        {
            FinanceRequestId = id,
            FinanceCompanyId = profile.FinanceCompanyId,
            OfficerUserId = officerId,
            PrincipalLkr = principal,
            AnnualInterestRate = rate,
            DurationMonths = months,
            UpfrontFeeLkr = fee,
            MonthlyPaymentLkr = payments.MonthlyPayment,
            FinalPaymentLkr = payments.FinalPayment,
            TotalPaymentLkr = payments.TotalPayment
        };
        db.FinanceOffers.Add(offer);
        try { await db.SaveChangesAsync(cancellationToken); }
        catch (DbUpdateException ex) when (ex.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            return Results.Conflict(new { message = "Your company has already submitted an offer." });
        }
        await transaction.CommitAsync(cancellationToken);
        return Results.Json(new
        {
            offer.Id,
            offer.FinanceRequestId,
            offer.PrincipalLkr,
            offer.AnnualInterestRate,
            offer.DurationMonths,
            offer.UpfrontFeeLkr,
            offer.MonthlyPaymentLkr,
            offer.FinalPaymentLkr,
            offer.TotalPaymentLkr,
            offer.CreatedAtUtc
        }, statusCode: StatusCodes.Status201Created);
    }
    private static async Task<IResult> GetMineAsync(
    ClaimsPrincipal user,
    LeasoraDbContext db,
    CancellationToken cancellationToken)
    {
        var customerId =
            user.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? user.FindFirstValue(JwtRegisteredClaimNames.Sub);

        if (string.IsNullOrWhiteSpace(customerId))
            return Results.Unauthorized();

        var offers = await db.FinanceOffers
            .AsNoTracking()
            .Where(offer => offer.FinanceRequest.CustomerId == customerId)
            .OrderByDescending(offer => offer.CreatedAtUtc)
            .Select(offer => new
            {
                offer.Id,
                offer.FinanceRequestId,
                offer.FinanceRequest.FinanceNeed,
                CompanyName = offer.FinanceCompany.Name,
                offer.PrincipalLkr,
                offer.AnnualInterestRate,
                offer.DurationMonths,
                offer.UpfrontFeeLkr,
                offer.MonthlyPaymentLkr,
                offer.FinalPaymentLkr,
                offer.TotalPaymentLkr,
                offer.Status,
                offer.RespondedAtUtc,
                offer.CreatedAtUtc
            })
            .ToListAsync(cancellationToken);

        return Results.Ok(offers);
    }

    private static async Task<IResult> RespondAsync(
        Guid id, FinanceOfferStatus decision, ClaimsPrincipal user,
        LeasoraDbContext db, CancellationToken cancellationToken)
    {
        var customerId = user.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? user.FindFirstValue(JwtRegisteredClaimNames.Sub);
        if (string.IsNullOrWhiteSpace(customerId)) return Results.Unauthorized();

        // Serialize decisions for the same request across concurrent API instances.
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var requestId = await db.FinanceOffers.AsNoTracking()
            .Where(o => o.Id == id && o.FinanceRequest.CustomerId == customerId)
            .Select(o => (Guid?)o.FinanceRequestId)
            .SingleOrDefaultAsync(cancellationToken);
        if (requestId is null) return Results.NotFound();

        var requests = await db.FinanceRequests
            .FromSqlInterpolated($"""SELECT * FROM "FinanceRequests" WHERE "Id" = {requestId.Value} AND "CustomerId" = {customerId} FOR UPDATE""")
            .ToListAsync(cancellationToken);
        var request = requests.SingleOrDefault();
        if (request is null) return Results.NotFound();
        var offer = await db.FinanceOffers.SingleOrDefaultAsync(
            o => o.Id == id && o.FinanceRequestId == request.Id, cancellationToken);
        if (offer is null) return Results.NotFound();
        if (offer.Status != FinanceOfferStatus.Pending ||
            (request.Status != FinanceRequestStatus.Submitted && request.Status != FinanceRequestStatus.UnderReview))
            return Results.Conflict(new { message = "This offer or request is no longer open." });

        var now = DateTimeOffset.UtcNow;
        offer.Status = decision;
        offer.RespondedAtUtc = now;
        if (decision == FinanceOfferStatus.Accepted)
        {
            request.Status = FinanceRequestStatus.Closed;
            var others = await db.FinanceOffers.Where(o => o.FinanceRequestId == request.Id &&
                o.Id != id && o.Status == FinanceOfferStatus.Pending).ToListAsync(cancellationToken);
            foreach (var other in others)
            {
                other.Status = FinanceOfferStatus.Superseded;
                other.RespondedAtUtc = now;
            }
        }
        try
        {
            await db.SaveChangesAsync(cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            return Results.Conflict(new { message = "This offer has already changed. Refresh and try again." });
        }
        catch (DbUpdateException ex) when (ex.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            return Results.Conflict(new { message = "An offer has already been accepted for this request." });
        }
        return Results.Ok(new { offer.Id, offer.Status, offer.RespondedAtUtc });
    }
}
