package com.jobserv.job.dto;

import jakarta.validation.constraints.NotBlank;
import org.hibernate.validator.constraints.Length;

public class CompanyPostDTO {
    @NotBlank(message = "name cannot be null")
    public String name;

    @Length(max = 100)
    public String city;
}
