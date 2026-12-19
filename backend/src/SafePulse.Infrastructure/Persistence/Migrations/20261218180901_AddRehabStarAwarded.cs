using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace SafePulse.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddRehabStarAwarded : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "StarAwarded",
                table: "UserExerciseLogs",
                type: "bit",
                nullable: false,
                defaultValue: false);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "StarAwarded",
                table: "UserExerciseLogs");
        }
    }
}
