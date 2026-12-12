package com.jobserv.job.service.interfaces;

import com.jobserv.job.dto.OfferDTO;
import com.jobserv.job.dto.OfferPostDTO;
import com.jobserv.job.entity.Offer;

public interface IOfferService extends
        IGetItem<Offer>,
        ICollection<Offer>,
        ICreate<Offer, OfferDTO>,
        IUpdate<Offer, OfferPostDTO>,
        IDelete
{
}
