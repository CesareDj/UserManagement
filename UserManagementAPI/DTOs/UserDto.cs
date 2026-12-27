using System.ComponentModel.DataAnnotations;

namespace UserManagementAPI.DTOs;

public class UserDto
{
    public int Id { get; set; }

    [Required]
    [EmailAddress]
    [StringLength(256)]
    public string? Email { get; set; }

    [Required]
    [StringLength(100)]
    public string? First { get; set; }

    [Required]
    [StringLength(100)]
    public string? Last { get; set; }

    [Required]
    [StringLength(200)]
    public string? Company { get; set; }

    public DateTime? CreatedAt { get; set; }

    [Required]
    [StringLength(100)]
    public string? Country { get; set; }
}
