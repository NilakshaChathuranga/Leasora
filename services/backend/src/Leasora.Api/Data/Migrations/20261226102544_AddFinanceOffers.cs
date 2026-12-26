using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Leasora.Api.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddFinanceOffers : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "FinanceOffers",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    FinanceRequestId = table.Column<Guid>(type: "uuid", nullable: false),
                    FinanceCompanyId = table.Column<Guid>(type: "uuid", nullable: false),
                    OfficerUserId = table.Column<string>(type: "text", nullable: false),
                    PrincipalLkr = table.Column<decimal>(type: "numeric(18,2)", precision: 18, scale: 2, nullable: false),
                    AnnualInterestRate = table.Column<decimal>(type: "numeric(7,4)", precision: 7, scale: 4, nullable: false),
                    DurationMonths = table.Column<int>(type: "integer", nullable: false),
                    UpfrontFeeLkr = table.Column<decimal>(type: "numeric(18,2)", precision: 18, scale: 2, nullable: false),
                    MonthlyPaymentLkr = table.Column<decimal>(type: "numeric(18,2)", precision: 18, scale: 2, nullable: false),
                    TotalPaymentLkr = table.Column<decimal>(type: "numeric(18,2)", precision: 18, scale: 2, nullable: false),
                    CreatedAtUtc = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_FinanceOffers", x => x.Id);
                    table.ForeignKey(
                        name: "FK_FinanceOffers_FinanceCompanies_FinanceCompanyId",
                        column: x => x.FinanceCompanyId,
                        principalTable: "FinanceCompanies",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_FinanceOffers_FinanceOfficerProfiles_OfficerUserId",
                        column: x => x.OfficerUserId,
                        principalTable: "FinanceOfficerProfiles",
                        principalColumn: "UserId",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_FinanceOffers_FinanceRequests_FinanceRequestId",
                        column: x => x.FinanceRequestId,
                        principalTable: "FinanceRequests",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_FinanceOffers_FinanceCompanyId",
                table: "FinanceOffers",
                column: "FinanceCompanyId");

            migrationBuilder.CreateIndex(
                name: "IX_FinanceOffers_FinanceRequestId_FinanceCompanyId",
                table: "FinanceOffers",
                columns: new[] { "FinanceRequestId", "FinanceCompanyId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_FinanceOffers_OfficerUserId",
                table: "FinanceOffers",
                column: "OfficerUserId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "FinanceOffers");
        }
    }
}
