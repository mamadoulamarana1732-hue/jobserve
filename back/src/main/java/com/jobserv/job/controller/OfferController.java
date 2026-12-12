package com.jobserv.job.controller;

import com.fasterxml.jackson.annotation.JsonView;
import com.jobserv.job.controllerException.InvalidFileException;
import com.jobserv.job.dto.OfferDTO;
import com.jobserv.job.dto.OfferPostDTO;
import com.jobserv.job.entity.Offer;
import com.jobserv.job.service.interfaces.IOfferService;
import com.jobserv.job.view.OfferView;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@AllArgsConstructor
@RestController
@RequestMapping("/api/offer")
public class OfferController {

    private final IOfferService offerService;

    @GetMapping("/{id}")
    @JsonView(OfferView.OfferViewDetail.class)
    public Offer getOfferById(@PathVariable String id){
        return offerService.getById(id);
    }

    @GetMapping
    @JsonView(OfferView.OfferViewList.class)
    public List<Offer> getOffers(){
        return offerService.getCollection();
    }

    @PostMapping
    @JsonView(OfferView.OfferViewList.class)
    @ResponseStatus(HttpStatus.CREATED)
    public Offer createOffer(@Valid @RequestBody OfferDTO dto) {
        return offerService.create(dto);
    }

    @PutMapping("/{id}")
    @JsonView(OfferView.OfferViewList.class)
    @ResponseStatus(HttpStatus.CREATED)
    //@PreAuthorize("@userVoter.canEdit(#id, authentication)")
    public Offer updateOffer(@Valid @PathVariable String id, @RequestBody OfferPostDTO dto) {
        return offerService.update(id, dto);
    }

    @DeleteMapping("/{id}")
    @JsonView(OfferView.OfferViewList.class)
    public boolean delete(@PathVariable String id) throws InvalidFileException {
        return offerService.delete(id);
    }
}
