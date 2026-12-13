package com.jobserv.job.service;


import com.jobserv.job.dto.JwtTokenResponse;
import com.jobserv.job.dto.LoginDTO;
import com.jobserv.job.entity.User;
import com.jobserv.job.security.JwtService;
import lombok.AllArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class JwtAuthenticationService {

    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

    public JwtTokenResponse authenticate(LoginDTO dto) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(dto.username(), dto.password()));

        User user = (User) authentication.getPrincipal();
        assert user != null;
        String token = jwtService.generateToken(user);
        return new JwtTokenResponse(token);
    }

}

