package com.jobserv.job.service;

import com.jobserv.job.dto.OfferDTO;
import com.jobserv.job.dto.OfferPostDTO;
import com.jobserv.job.entity.Application;
import com.jobserv.job.entity.Company;
import com.jobserv.job.entity.Offer;
import com.jobserv.job.entity.User;
import com.jobserv.job.repository.OfferRepository;
import com.jobserv.job.service.interfaces.IOfferService;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@AllArgsConstructor
public class OfferServiceImpl implements IOfferService {

    private OfferRepository offerRepository;
    private UserServiceImpl userService;
    private CompanyServiceImpl companyService;
    private ApplicationServiceImpl applicationService;

    @Override
    public List<Offer> getCollection() {
        return offerRepository.findAll();
    }

    @Override
    public Offer create(OfferDTO dto) {

        User user = userService.getById("26");
        Application application = applicationService.getById("2");

        // Récupération de l'entreprise sélectionnée
        Company company = companyService.getById(
                String.valueOf(dto.companyId)
        );

        if (company == null) {
            throw new RuntimeException("Entreprise introuvable");
        }

        if (dto.applicationId != null) {
            application = applicationService.getById(
                    String.valueOf(dto.applicationId)
            );

            if (application == null) {
                throw new RuntimeException("Candidature introuvable");
            }
        }

        Offer offer = new Offer();

        offer.setUser(user);
        offer.setCompany(company);
        offer.setApplication(application);

        offer.setTitle(dto.title);
        offer.setRating(dto.rating);
        offer.setProbability(dto.probability);

        LocalDateTime date = LocalDateTime.now();

        offer.setLastUpdatedAt(date);
        offer.setCreatedAt(date);

        offer.setIsSpeculative(dto.isSpeculative);
        offer.setHasCorrectDiplomaLevel(dto.hasCorrectDiplomaLevel);
        offer.setHasConnection(dto.hasConnection);
        offer.setGotJobInterview(dto.gotJobInterview);

        offerRepository.saveAndFlush(offer);

        return offer;
    }

    @Override
    public Offer getById(String id) {
        return offerRepository.findById(Long.parseLong(id)).orElse(null);
    }

    @Override
    public Offer update(String id, OfferPostDTO dto) {

        Offer offer = getById(id);

        if (offer != null) {

            offer.setTitle(dto.title);
            offer.setRating(dto.rating);
            offer.setProbability(dto.probability);

            LocalDateTime date = LocalDateTime.now();
            offer.setLastUpdatedAt(date);

            offer.setIsSpeculative(dto.isSpeculative);
            offer.setHasCorrectDiplomaLevel(dto.hasCorrectDiplomaLevel);
            offer.setHasConnection(dto.hasConnection);
            offer.setGotJobInterview(dto.gotJobInterview);

            offerRepository.saveAndFlush(offer);
        }

        return offer;
    }

    @Override
    public boolean delete(String id) {
        try {
            offerRepository.deleteById(Long.parseLong(id));
            return true;
        } catch (NumberFormatException e) {
            System.out.println(e.getMessage());
            return false;
        }
    }
}
