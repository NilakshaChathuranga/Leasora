using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Leasora.Api.Data.Migrations
{
    /// <inheritdoc />
    public partial class LinkFinanceRequestsToCustomers : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateIndex(
                name: "IX_FinanceRequests_CustomerId",
                table: "FinanceRequests",
                column: "CustomerId");

            migrationBuilder.AddForeignKey(
                name: "FK_FinanceRequests_AspNetUsers_CustomerId",
                table: "FinanceRequests",
                column: "CustomerId",
                principalTable: "AspNetUsers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_FinanceRequests_AspNetUsers_CustomerId",
                table: "FinanceRequests");

            migrationBuilder.DropIndex(
                name: "IX_FinanceRequests_CustomerId",
                table: "FinanceRequests");
        }
    }
}
