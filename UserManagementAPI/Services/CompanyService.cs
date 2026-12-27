using System.Linq.Expressions;
using Microsoft.EntityFrameworkCore;
using UserManagementAPI.Data;
using UserManagementAPI.DTOs;
using UserManagementAPI.Models;

namespace UserManagementAPI.Services;

public class CompanyService(UserManagementDbContext context) : ICompanyService
{
    private readonly UserManagementDbContext _context = context;

    private static readonly Expression<Func<Company, CompanyResponse>> ToResponse = c => new CompanyResponse
    {
        Id = c.Id,
        Name = c.Name,
        CreatedAt = c.CreatedAt,
        UpdatedAt = c.UpdatedAt
    };

    public IAsyncEnumerable<CompanyResponse> GetCompaniesAsync()
    {
        return _context.Companies
            .AsNoTracking()
            .Where(c => c.DeletedAt == null)
            .OrderBy(c => c.Id)
            .Select(ToResponse)
            .AsAsyncEnumerable();
    }

    public async Task<CompanyResponse?> GetCompanyAsync(int id)
    {
        return await _context.Companies
            .AsNoTracking()
            .Where(c => c.Id == id && c.DeletedAt == null)
            .Select(ToResponse)
            .FirstOrDefaultAsync().ConfigureAwait(false);
    }

    public async Task<Company> CreateCompanyAsync(Company? company)
    {
        ArgumentNullException.ThrowIfNull(company);

        _ = _context.Companies.Add(company);
        _ = await _context.SaveChangesAsync().ConfigureAwait(false);

        return company;
    }

    public async Task<Company?> UpdateCompanyAsync(Company? company)
    {
        ArgumentNullException.ThrowIfNull(company);

        if (company.Id <= 0)
        {
            throw new ArgumentException("Company ID is not valid.");
        }

        Company? existingCompany = await _context.Companies.FindAsync(company.Id).ConfigureAwait(false);

        if (existingCompany == null || existingCompany.DeletedAt != null)
        {
            throw new ArgumentException($"No company with ID {company.Id} exists.");
        }

        if (string.IsNullOrEmpty(company.Name) || existingCompany.Name == company.Name)
        {
            throw new ArgumentException("New name is invalid.");
        }

        existingCompany.Name = company.Name;

        try
        {
            _ = await _context.SaveChangesAsync().ConfigureAwait(false);
        }
        catch (DbUpdateConcurrencyException)
        {
            if (!await _context.Companies.AnyAsync(e => e.Id == company.Id).ConfigureAwait(false))
            {
                throw new ArgumentException($"No company with ID {company.Id} exists.");
            }
            else
            {
                throw;
            }
        }

        return existingCompany;
    }

    public async Task<Company?> DeleteCompanyAsync(int id)
    {
        Company? company = await _context.Companies.FindAsync(id).ConfigureAwait(false);

        if (company == null || company.DeletedAt != null)
        {
            return null;
        }

        _ = _context.Companies.Remove(company);
        _ = await _context.SaveChangesAsync().ConfigureAwait(false);

        return company;
    }
}
