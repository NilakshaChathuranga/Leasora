using System.ComponentModel.DataAnnotations;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Leasora.Api.Contracts.Finance;
using Leasora.Api.Data;
using Leasora.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace Leasora.Api.Endpoints;

public static class FinanceRequestEndpoints
{
    public static IEndpointRouteBuilder MapFinanceRequestEndpoints(
        this IEndpointRouteBuilder endpoints)
    {
        endpoints.MapPost(
            "/api/finance-requests",
            CreateAsync)
            .RequireAuthorization(policy =>
                policy.RequireRole(ApplicationRoles.Customer))
            .WithTags("Finance Requests");
        endpoints.MapGet(
            "/api/finance-requests",
            GetMineAsync)
            .RequireAuthorization(policy =>
                policy.RequireRole(ApplicationRoles.Customer))
            .WithTags("Finance Requests");
        return endpoints;
    }

    private static async Task<IResult> CreateAsync(
        CreateFinanceRequest request,
        ClaimsPrincipal user,
        LeasoraDbContext db,
        CancellationToken cancellationToken)
    {
        var customerId =
            user.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? user.FindFirstValue(JwtRegisteredClaimNames.Sub);

        if (string.IsNullOrWhiteSpace(customerId))
        {
            return Results.Unauthorized();
        }

        var errors = new List<ValidationResult>();

        if (!Validator.TryValidateObject(
            request,
            new ValidationContext(request),
            errors,
            validateAllProperties: true))
        {
            return Results.BadRequest(new
            {
                messages = errors.Select(error => error.ErrorMessage)
            });
        }

        var financeRequest = new FinanceRequest
        {
            CustomerId = customerId,
            FinanceNeed = request.FinanceNeed.Trim(),
            Location = request.Location.Trim(),
            AmountLkr = request.AmountLkr,
            MonthlyPaymentLkr = request.MonthlyPaymentLkr
        };

        db.FinanceRequests.Add(financeRequest);

        await db.SaveChangesAsync(cancellationToken);

        return Results.Ok(new
        {
            financeRequest.Id,
            financeRequest.Status,
            financeRequest.CreatedAtUtc
        });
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

        var requests = await db.FinanceRequests
            .Where(request => request.CustomerId == customerId)
            .OrderByDescending(request => request.CreatedAtUtc)
            .Select(request => new
            {
                request.Id,
                request.FinanceNeed,
                request.Location,
                request.AmountLkr,
                request.MonthlyPaymentLkr,
                request.Status,
                request.CreatedAtUtc
            })
            .ToListAsync(cancellationToken);

        return Results.Ok(requests);
    }
}