package com.jobserv.job.entity;

import com.fasterxml.jackson.annotation.JsonView;
import com.jobserv.job.view.CompanyView;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;
import java.util.List;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Company {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @JsonView(CompanyView.Id.class)
    private Long id;

    @Column(nullable = false)
    @JsonView(CompanyView.Name.class)
    private String name;

    @Column(length = 100)
    @JsonView(CompanyView.City.class)
    private String city;

    @Column(nullable = false, updatable = false)
    @CreationTimestamp
    private LocalDateTime createdAt;

    @ManyToOne(optional = false)
    @JoinColumn(nullable = false)
    private User user;

    @OneToMany(mappedBy = "company", cascade = CascadeType.REMOVE, orphanRemoval = true)
    @JsonView(CompanyView.Offers.class)
    private List<Offer> offers;
}
