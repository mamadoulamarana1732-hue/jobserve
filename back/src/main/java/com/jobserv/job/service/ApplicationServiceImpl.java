package com.jobserv.job.service;

import com.jobserv.job.dto.ApplicationDTO;
import com.jobserv.job.entity.Application;
import com.jobserv.job.entity.Offer;
import com.jobserv.job.entity.Status;
import com.jobserv.job.repository.ApplicationRepository;
import com.jobserv.job.repository.OfferRepository;
import com.jobserv.job.repository.StatusRepository;
import com.jobserv.job.service.interfaces.IApplicationService;
import lombok.AllArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.List;

@Service
@AllArgsConstructor
public class ApplicationServiceImpl implements IApplicationService {

    private final ApplicationRepository applicationRepository;
    private final StatusRepository statusRepository;
    private final OfferRepository offerRepository;

    @Override
    public List<Application> getCollection() {
        return applicationRepository.findAll();
    }

    @Override
    @Transactional
    public Application create(ApplicationDTO dto) {

        Status status = statusRepository.findById(Long.parseLong(dto.statusId))
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.BAD_REQUEST, "Statut introuvable"));

        Offer offer = null;

        LocalDateTime date = LocalDateTime.now();

        Application application = new Application();
        application.setStatus(status);
        application.setAppliedForAt(parseDate(dto.appliedForAt));
        application.setCreatedAt(date);
        application.setLastUpdatedAt(date);
        applicationRepository.saveAndFlush(application);

        if (offer != null) {
            offer.setApplication(application);
            offer.setLastUpdatedAt(date);
            offerRepository.saveAndFlush(offer);
        }

        return application;
    }

    private LocalDateTime parseDate(String value) {
        try {
            if (value.contains("/")) {
                // format jj/MM/aaaa
                return LocalDate.parse(value, DateTimeFormatter.ofPattern("dd/MM/yyyy"))
                        .atStartOfDay();
            }
            if (value.length() == 10) {
                // format aaaa-MM-jj
                return LocalDate.parse(value).atStartOfDay();
            }
            return LocalDateTime.parse(value); // format ISO complet
        } catch (DateTimeParseException e) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Format de date invalide : " + value);
        }
    }

    @Override
    public boolean delete(String id) {
        return false;
    }

    @Override
    public Application getById(String id) {
        return applicationRepository.findById(Long.parseLong(id)).orElse(null);
    }

    @Override
    public Application update(String id, ApplicationDTO dto) {
        return null;
    }
}