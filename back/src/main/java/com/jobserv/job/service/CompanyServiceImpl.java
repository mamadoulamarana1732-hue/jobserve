package com.jobserv.job.service;

import com.jobserv.job.dto.CompanyDTO;
import com.jobserv.job.dto.CompanyPostDTO;
import com.jobserv.job.entity.Company;
import com.jobserv.job.entity.User;
import com.jobserv.job.repository.CompanyRepository;
import com.jobserv.job.service.interfaces.ICompanyService;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@AllArgsConstructor
public class CompanyServiceImpl implements ICompanyService {

    private CompanyRepository companyRepository;
    private UserServiceImpl userService;

    @Override
    public List<Company> getCollection() {
        return companyRepository.findAll();
    }

    @Override
    public Company create(CompanyDTO dto) {
        User user = userService.getById("26");
        Company company = new Company();
        company.setName(dto.name);
        company.setCity(dto.city);
        company.setUser(user);
        LocalDateTime date = LocalDateTime.now();
        company.setCreatedAt(date);
        companyRepository.saveAndFlush(company);
        return company;
    }

    @Override
    public boolean delete(String id) {
        return false;
    }

    @Override
    public Company getById(String id) {
        return companyRepository.findById(Long.parseLong(id)).orElse(null);
    }

    @Override
    public Company update(String id, CompanyPostDTO dto) {
        Company company = getById(id);
        if(company != null){
            company.setName(dto.name);
            company.setCity(dto.city);
            LocalDateTime date = LocalDateTime.now();
            company.setCreatedAt(date);
            companyRepository.saveAndFlush(company);
        }
        return company;
    }

   /* @Override
    public Company update(String id, CompanyDTO dto) {
        Company company = getById(id);
        if(company != null){
            company.setName(dto.name);
            company.setCity(dto.city);
            LocalDateTime date = LocalDateTime.now();
            company.setCreatedAt(date);
            companyRepository.saveAndFlush(company);
        }
        return company;
    }*/
}
