package com.jobserv.job.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import org.hibernate.validator.constraints.Length;

public class UserPostDTO {

    @NotBlank(message = "email cannot be null")
    @Email
    @Length(max = 255)
    public String email;

    @NotBlank(message = "firstname cannot be null")
    public String firstname;

    @NotBlank(message = "lastname cannot be null")
    public String lastname;

    @NotBlank(message = "username cannot be null")
    public String username;

    @NotBlank(message = "password cannot be null")
    @Pattern(regexp = "^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[#?!@$%^&*-]).{8,}$", message ="at least 8 characters, one uppercase letter, one lowercase letter, and one special character")
    public String password;
}
