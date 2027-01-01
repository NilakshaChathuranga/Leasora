using Leasora.Api.Models;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Leasora.Api.Data;

public class LeasoraDbContext : IdentityDbContext<ApplicationUser>
{
    public LeasoraDbContext(
        DbContextOptions<LeasoraDbContext> options)
        : base(options)
    {
    }

    public DbSet<FinanceCompany> FinanceCompanies
        => Set<FinanceCompany>();

    public DbSet<FinanceOfficerProfile> FinanceOfficerProfiles
        => Set<FinanceOfficerProfile>();
    public DbSet<Vehicle> Vehicles => Set<Vehicle>();
    public DbSet<SavedVehicle> SavedVehicles => Set<SavedVehicle>();
    public DbSet<FinanceOffer> FinanceOffers => Set<FinanceOffer>();
    public DbSet<FinanceRequest> FinanceRequests => Set<FinanceRequest>();
    // Provides access to the provinces stored in the database.
    public DbSet<Province> Provinces => Set<Province>();

    // Provides access to districts, each belonging to a province.
    public DbSet<District> Districts => Set<District>();

    // Provides access to records linking officers to the districts they serve.
    public DbSet<OfficerServiceDistrict> OfficerServiceDistricts
        => Set<OfficerServiceDistrict>();
    protected override void OnModelCreating(ModelBuilder builder)
    {
        base.OnModelCreating(builder);
        builder.Entity<SavedVehicle>(saved =>
        {
            saved.HasKey(x => new { x.CustomerId, x.VehicleId });

            saved.HasOne(x => x.Customer)
                .WithMany()
                .HasForeignKey(x => x.CustomerId)
                .OnDelete(DeleteBehavior.Restrict);

            saved.HasOne(x => x.Vehicle)
                .WithMany()
                .HasForeignKey(x => x.VehicleId)
                .OnDelete(DeleteBehavior.Cascade);
        });
        builder.Entity<FinanceOffer>(offer =>
        {
            offer.HasIndex(x => new { x.FinanceRequestId, x.FinanceCompanyId }).IsUnique();
            offer.Property(x => x.Status).IsConcurrencyToken();
            offer.HasIndex(x => x.FinanceRequestId).IsUnique().HasFilter("\"Status\" = 1");
            offer.Property(x => x.PrincipalLkr).HasPrecision(18, 2);
            offer.Property(x => x.AnnualInterestRate).HasPrecision(7, 4);
            offer.Property(x => x.UpfrontFeeLkr).HasPrecision(18, 2);
            offer.Property(x => x.MonthlyPaymentLkr).HasPrecision(18, 2);
            offer.Property(x => x.FinalPaymentLkr).HasPrecision(18, 2);
            offer.Property(x => x.TotalPaymentLkr).HasPrecision(18, 2);
            offer.HasOne(x => x.FinanceRequest).WithMany().HasForeignKey(x => x.FinanceRequestId).OnDelete(DeleteBehavior.Restrict);
            offer.HasOne(x => x.FinanceCompany).WithMany().HasForeignKey(x => x.FinanceCompanyId).OnDelete(DeleteBehavior.Restrict);
            offer.HasOne(x => x.OfficerProfile).WithMany().HasForeignKey(x => x.OfficerUserId).OnDelete(DeleteBehavior.Restrict);
        });
        builder.Entity<FinanceRequest>()
    .HasOne<ApplicationUser>()
    .WithMany()
    .HasForeignKey(request => request.CustomerId)
    .OnDelete(DeleteBehavior.Restrict);

        builder.Entity<FinanceOfficerProfile>()
            .HasOne(profile => profile.User)
            .WithOne()
            .HasForeignKey<FinanceOfficerProfile>(
                profile => profile.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        // Add this new reviewer relationship:
        builder.Entity<FinanceOfficerProfile>()
            .HasOne(profile => profile.ReviewedByUser)
            .WithMany()
            .HasForeignKey(profile => profile.ReviewedByUserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.Entity<FinanceOfficerProfile>()
            .HasOne(profile => profile.FinanceCompany)
            .WithMany()
            .HasForeignKey(profile => profile.FinanceCompanyId)
            .OnDelete(DeleteBehavior.Restrict);

        // Each district belongs to one province.
        // A province can contain many districts.
        builder.Entity<District>()
            .HasOne(district => district.Province)
            .WithMany()
            .HasForeignKey(district => district.ProvinceId)
            .OnDelete(DeleteBehavior.Restrict);

        // Prevents assigning the same district to the same officer twice.
        builder.Entity<OfficerServiceDistrict>()
            .HasKey(service => new
            {
                service.OfficerUserId,
                service.DistrictId
            });

        // One officer profile can have many service-district records.
        builder.Entity<OfficerServiceDistrict>()
            .HasOne(service => service.OfficerProfile)
            .WithMany()
            .HasForeignKey(service => service.OfficerUserId)
            .OnDelete(DeleteBehavior.Restrict);

        // One district can be served by many officers.
        builder.Entity<OfficerServiceDistrict>()
            .HasOne(service => service.District)
            .WithMany()
            .HasForeignKey(service => service.DistrictId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
