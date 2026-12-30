using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Leasora.Api.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddFinanceOfferDecisions : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTimeOffset>(
                name: "RespondedAtUtc",
                table: "FinanceOffers",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "Status",
                table: "FinanceOffers",
                type: "integer",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.CreateIndex(
                name: "IX_FinanceOffers_FinanceRequestId",
                table: "FinanceOffers",
                column: "FinanceRequestId",
                unique: true,
                filter: "\"Status\" = 1");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_FinanceOffers_FinanceRequestId",
                table: "FinanceOffers");

            migrationBuilder.DropColumn(
                name: "RespondedAtUtc",
                table: "FinanceOffers");

            migrationBuilder.DropColumn(
                name: "Status",
                table: "FinanceOffers");
        }
    }
}
