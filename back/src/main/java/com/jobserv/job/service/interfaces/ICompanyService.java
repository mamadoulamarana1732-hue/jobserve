package com.jobserv.job.service.interfaces;

import com.jobserv.job.dto.CompanyDTO;
import com.jobserv.job.dto.CompanyPostDTO;
import com.jobserv.job.entity.Company;

public interface ICompanyService extends
        IGetItem<Company>,
        ICollection<Company>,
        ICreate<Company, CompanyDTO>,
        IUpdate<Company, CompanyPostDTO>,
        IDelete
{
}
