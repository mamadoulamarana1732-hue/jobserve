package com.jobserv.job.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonView;
import com.jobserv.job.view.UserView;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import java.util.Collections;

import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
public class User implements UserDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @JsonView(UserView.Id.class)
    private Long id;

    @Column(nullable = false)
    @JsonView(UserView.Email.class)
    private String email;

    @Column(nullable = false)
    @JsonView(UserView.Firstname.class)
    private String firstname;

    @Column(nullable = false)
    @JsonView(UserView.Lastname.class)
    private String lastname;

    @Column(nullable = false)
    @JsonView(UserView.Username.class)
    private String username;

    @JsonIgnore
    @Column(nullable = false)
    private String password;

    @Column(nullable = false, updatable = false)
    @CreationTimestamp
    private LocalDateTime createdAt;

    @OneToMany(mappedBy = "user", orphanRemoval = true)
    @JsonView(UserView.Companies.class)
    private List<Company> companies;

    @OneToMany(mappedBy = "user", orphanRemoval = true)
    @JsonView(UserView.Offers.class)
    private List<Offer> offers;

    /*@Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return List.of();
    }*/
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return Collections.emptyList();
    }
}
