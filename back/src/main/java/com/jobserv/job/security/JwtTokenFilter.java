package com.jobserv.job.security;

import com.jobserv.job.entity.User;
import com.jobserv.job.service.interfaces.IUserService;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

@AllArgsConstructor
public class JwtTokenFilter extends OncePerRequestFilter {

    private final JwtService jwtService;
    private final IUserService userService;

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            @NotNull HttpServletResponse response,
            @NotNull FilterChain filterChain
    ) throws ServletException, IOException {
        String authorizedHeader = request.getHeader("Authorization");
        String token;
        String userId;

        if (authorizedHeader != null
                && authorizedHeader.startsWith("Bearer ")
                && authorizedHeader.length() > 7
        ) {
            token = authorizedHeader.substring(7);

            try {
                // Lève une JwtException si le token est expiré, mal signé ou mal formé
                userId = jwtService.extractUserId(token);
                User user = userService.getById(userId);

                if (user != null && jwtService.validateToken(token, user)) {
                    UsernamePasswordAuthenticationToken authToken = new UsernamePasswordAuthenticationToken(
                            user, null, List.of()
                    );
                    authToken.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
                    SecurityContextHolder.getContext().setAuthentication(authToken);
                }
            } catch (JwtException | IllegalArgumentException e) {
                // Token invalide : on ne connecte personne, la filterChain renverra un refus (401/403)
                // au lieu de laisser remonter l'exception (erreur 500)
                SecurityContextHolder.clearContext();
            }
        }

        filterChain.doFilter(request, response);
    }
}
