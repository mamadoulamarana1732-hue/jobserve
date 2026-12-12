package com.jobserv.job.dto;

import jakarta.validation.constraints.NotBlank;

public class ApplicationDTO {

    @NotBlank(message = "appliedForAt cannot be null")
    public String appliedForAt;

    @NotBlank(message = "statusId cannot be null")
    public String statusId;

    public Long applicationId;
}
