using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking;
using UserManagementAPI.Models;

namespace UserManagementAPI.Data;

public class UserManagementDbContext : DbContext
{
    private readonly TimeProvider _timeProvider;

    public UserManagementDbContext(DbContextOptions<UserManagementDbContext> options)
        : this(options, TimeProvider.System)
    {
    }

    public UserManagementDbContext(DbContextOptions<UserManagementDbContext> options, TimeProvider timeProvider) : base(options)
    {
        _timeProvider = timeProvider;
    }

    public UserManagementDbContext()
    {
        _timeProvider = TimeProvider.System;
    }

    public virtual DbSet<Country> Countries { get; set; } = null!;
    public virtual DbSet<Company> Companies { get; set; } = null!;
    public virtual DbSet<User> Users { get; set; } = null!;

    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
    {
        ArgumentNullException.ThrowIfNull(optionsBuilder);

        if (!optionsBuilder.IsConfigured)
        {
            _ = optionsBuilder.UseSqlite("Data Source=UserManagement.db");
        }
    }

    public override async Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
    {
        DateTime currentTime = _timeProvider.GetLocalNow().LocalDateTime;

        foreach (EntityEntry? entry in ChangeTracker.Entries().Where(e => e.State == EntityState.Added))
        {
            if (entry.Entity is BaseEntity entity)
            {
                entity.CreatedAt = currentTime;
                entity.CreatedBy = "System";
                entity.UpdatedAt = null;
                entity.UpdatedBy = null;
                entity.DeletedAt = null;
                entity.DeletedBy = null;
            }
        }

        foreach (EntityEntry? entry in ChangeTracker.Entries().Where(e => e.State == EntityState.Modified))
        {
            if (entry.Entity is BaseEntity entity)
            {
                entity.UpdatedAt = currentTime;
                entity.UpdatedBy = "System";
            }
        }

        foreach (EntityEntry? entry in ChangeTracker.Entries().Where(e => e.State == EntityState.Deleted && e.Metadata.GetProperties().Any(x => x.Name == "DeletedAt")))
        {
            entry.State = EntityState.Unchanged;
            entry.CurrentValues["DeletedAt"] = currentTime;
            entry.CurrentValues["DeletedBy"] = "System";
        }

        return await base.SaveChangesAsync(cancellationToken).ConfigureAwait(false);
    }
}
