using System.ComponentModel.DataAnnotations;

namespace Leasora.Api.Contracts.Auth;

//email and password required for customer login.
public sealed class LoginCustomerRequest
{
    // Customer's registered email address.
    [Required]
    [EmailAddress]
    [MaxLength(256)]
    public string Email { get; set; } = string.Empty;

    // Customer's password.
    [Required]
    public string Password { get; set; } = string.Empty;
}