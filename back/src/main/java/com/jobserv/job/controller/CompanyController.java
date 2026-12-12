package com.jobserv.job.controller;

import com.fasterxml.jackson.annotation.JsonView;
import com.jobserv.job.dto.CompanyDTO;
import com.jobserv.job.dto.UserDTO;
import com.jobserv.job.entity.Company;
import com.jobserv.job.entity.User;
import com.jobserv.job.service.interfaces.ICompanyService;
import com.jobserv.job.view.CompanyView;
import com.jobserv.job.view.UserView;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@AllArgsConstructor
@RestController
@RequestMapping("/api/company")
public class CompanyController {

    private final ICompanyService companyService;

    @GetMapping("/{id}")
    @JsonView(CompanyView.CompanyViewDetails.class)
    public Company getCompanyById(@PathVariable String id){
        return companyService.getById(id);
    }

    @GetMapping
    @JsonView(CompanyView.CompanyViewList.class)
    public List<Company> getCompanies(){
        return companyService.getCollection();
    }

    @PostMapping
    @JsonView(CompanyView.CompanyViewList.class)
    @ResponseStatus(HttpStatus.CREATED)
    public Company createCompany(@Valid @RequestBody CompanyDTO dto) {
        return companyService.create(dto);
    }
}
