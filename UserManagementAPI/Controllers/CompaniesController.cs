using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using UserManagementAPI.DTOs;
using UserManagementAPI.Models;
using UserManagementAPI.Services;

namespace UserManagementAPI.Controllers;

[ApiController]
[Authorize]
[Route("[controller]")]
public class CompaniesController(ICompanyService companyService) : ControllerBase
{
    private readonly ICompanyService _companyService = companyService;

    // GET: api/Companies
    [HttpGet]
    public IAsyncEnumerable<CompanyResponse> GetCompaniesAsync() => _companyService.GetCompaniesAsync();

    // GET: api/Companies/5
    [HttpGet("{id}")]
    public async Task<ActionResult<CompanyResponse>> GetCompanyAsync(int id)
    {
        CompanyResponse? company = await _companyService.GetCompanyAsync(id).ConfigureAwait(false);

        return company == null ? (ActionResult<CompanyResponse>)NotFound() : (ActionResult<CompanyResponse>)company;
    }

    // POST: api/Companies
    [HttpPost]
    public async Task<ActionResult<Company>> PostCompanyAsync(Company company)
    {
        Company createdCompany = await _companyService.CreateCompanyAsync(company).ConfigureAwait(false);

        return CreatedAtAction(nameof(GetCompanyAsync), new { id = createdCompany.Id }, createdCompany);
    }

    // PUT: api/Companies
    [HttpPut]
    public async Task<IActionResult> PutCompanyAsync(Company company)
    {
        if (company == null || company.Id <= 0)
        {
            return BadRequest();
        }

        Company? updatedCompany = await _companyService.UpdateCompanyAsync(company).ConfigureAwait(false);

        return updatedCompany == null ? NotFound() : NoContent();
    }

    // DELETE: api/Companies/5
    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteCompanyAsync(int id)
    {
        Company? company = await _companyService.DeleteCompanyAsync(id).ConfigureAwait(false);

        return company == null ? NotFound() : NoContent();
    }
}
