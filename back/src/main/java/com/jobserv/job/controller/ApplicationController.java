package com.jobserv.job.controller;

import com.fasterxml.jackson.annotation.JsonView;
import com.jobserv.job.dto.ApplicationDTO;
import com.jobserv.job.dto.OfferDTO;
import com.jobserv.job.entity.Application;
import com.jobserv.job.entity.Offer;
import com.jobserv.job.service.interfaces.IApplicationService;
import com.jobserv.job.view.ApplicationView;
import com.jobserv.job.view.OfferView;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@AllArgsConstructor
@RestController
@RequestMapping("/api/application")
public class ApplicationController {

    private final IApplicationService applicationService;

    @GetMapping("/{id}")
    @JsonView(ApplicationView.ApplicationViewDetails.class)
    public Application getApplicationById(@PathVariable String id){
        return applicationService.getById(id);
    }

    @GetMapping
    @JsonView(ApplicationView.ApplicationViewList.class)
    public List<Application> getApplications(){
        return applicationService.getCollection();
    }

    @PostMapping
    @JsonView(ApplicationView.ApplicationViewList.class)
    @ResponseStatus(HttpStatus.CREATED)
    public Application createApplication(@Valid @RequestBody ApplicationDTO dto) {
        return applicationService.create(dto);
    }
}
