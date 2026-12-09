using UserManagementAPI.DTOs;
using UserManagementAPI.Models;

namespace UserManagementAPI.Services;

public interface ICompanyService
{
    public IAsyncEnumerable<CompanyResponse> GetCompaniesAsync();
    public Task<CompanyResponse?> GetCompanyAsync(int id);
    public Task<Company> CreateCompanyAsync(Company company);
    public Task<Company?> UpdateCompanyAsync(Company company);
    public Task<Company?> DeleteCompanyAsync(int id);
}
