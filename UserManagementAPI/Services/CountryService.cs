using System.Linq.Expressions;
using Microsoft.EntityFrameworkCore;
using UserManagementAPI.Data;
using UserManagementAPI.DTOs;
using UserManagementAPI.Models;

namespace UserManagementAPI.Services;

public class CountryService(UserManagementDbContext context) : ICountryService
{
    private readonly UserManagementDbContext _context = context;

    private static readonly Expression<Func<Country, CountryResponse>> ToResponse = c => new CountryResponse
    {
        Id = c.Id,
        Name = c.Name,
        CreatedAt = c.CreatedAt,
        UpdatedAt = c.UpdatedAt
    };

    public IAsyncEnumerable<CountryResponse> GetCountriesAsync()
    {
        return _context.Countries
            .AsNoTracking()
            .Where(c => c.DeletedAt == null)
            .OrderBy(c => c.Id)
            .Select(ToResponse)
            .AsAsyncEnumerable();
    }

    public async Task<CountryResponse?> GetCountryAsync(int id)
    {
        return await _context.Countries
            .AsNoTracking()
            .Where(c => c.Id == id && c.DeletedAt == null)
            .Select(ToResponse)
            .FirstOrDefaultAsync().ConfigureAwait(false);
    }

    public async Task<Country> CreateCountryAsync(Country? country)
    {
        ArgumentNullException.ThrowIfNull(country);

        _ = _context.Countries.Add(country);
        _ = await _context.SaveChangesAsync().ConfigureAwait(false);

        return country;
    }

    public async Task<Country?> UpdateCountryAsync(Country? country)
    {
        ArgumentNullException.ThrowIfNull(country);

        if (country.Id <= 0)
        {
            throw new ArgumentException("Country ID is not valid.");
        }

        Country? existingCountry = await _context.Countries.FindAsync(country.Id).ConfigureAwait(false);

        if (existingCountry == null || existingCountry.DeletedAt != null)
        {
            throw new ArgumentException($"No country with ID {country.Id} exists.");
        }

        if (string.IsNullOrEmpty(country.Name) || existingCountry.Name == country.Name)
        {
            throw new ArgumentException("New name is invalid.");
        }

        existingCountry.Name = country.Name;

        try
        {
            _ = await _context.SaveChangesAsync().ConfigureAwait(false);
        }
        catch (DbUpdateConcurrencyException)
        {
            if (!await _context.Countries.AnyAsync(e => e.Id == country.Id).ConfigureAwait(false))
            {
                throw new ArgumentException($"No country with ID {country.Id} exists.");
            }
            else
            {
                throw;
            }
        }

        return existingCountry;
    }

    public async Task<Country?> DeleteCountryAsync(int id)
    {
        Country? country = await _context.Countries.FindAsync(id).ConfigureAwait(false);

        if (country == null || country.DeletedAt != null)
        {
            return null;
        }

        _ = _context.Countries.Remove(country);
        _ = await _context.SaveChangesAsync().ConfigureAwait(false);

        return country;
    }
}
