package com.jobserv.job.controller;

import com.fasterxml.jackson.annotation.JsonView;
import com.jobserv.job.dto.JwtTokenResponse;
import com.jobserv.job.dto.LoginDTO;
import com.jobserv.job.dto.UserDTO;
import com.jobserv.job.dto.UserPostDTO;
import com.jobserv.job.entity.User;
import com.jobserv.job.service.JwtAuthenticationService;
import com.jobserv.job.service.interfaces.IUserService;
import com.jobserv.job.view.UserView;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@AllArgsConstructor
@RestController
@RequestMapping("/api/user")
public class UserController {

    private final IUserService userService;
    private final JwtAuthenticationService jwtAuthenticationService;

    @GetMapping("/{id}")
    @JsonView(UserView.UserDetail.class)
    public User getUserById(@PathVariable String id){
        return userService.getById(id);
    }

    @PostMapping
    @JsonView(UserView.UserDetail.class)
    @ResponseStatus(HttpStatus.CREATED)
    public User createUser(@Valid @RequestBody UserDTO dto) {
        return userService.create(dto);
    }

    @PutMapping("/{id}")
    @JsonView(UserView.UserDetail.class)
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("@userVoter.canEdit(#id, authentication)")
    public User updateUser(@Valid @PathVariable String id, @RequestBody UserPostDTO dto) {
        return userService.update(id, dto);
    }
    @PostMapping("/login")
    public JwtTokenResponse login(@Valid @RequestBody LoginDTO dto) {
        return jwtAuthenticationService.authenticate(dto);
    }
}
