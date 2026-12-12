package com.jobserv.job.entity;

import com.fasterxml.jackson.annotation.JsonView;
import com.jobserv.job.view.OfferView;
import jakarta.persistence.*;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

@Entity
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Offer {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @JsonView(OfferView.Id.class)
    private Long id;

    @Column(nullable = false)
    @JsonView(OfferView.Title.class)
    private String title;

    @Column(nullable = false)
    @JsonView(OfferView.Rating.class)
    private Integer rating;

    @Column(nullable = false)
    @JsonView(OfferView.Probability.class)
    private Integer probability;

    @Column()
    @JsonView(OfferView.IsSpeculative.class)
    private Boolean isSpeculative;

    @Column()
    @JsonView(OfferView.HasConnection.class)
    private Boolean hasConnection;

    @Column()
    @JsonView(OfferView.HasCorrectDiplomaLevel.class)
    private Boolean hasCorrectDiplomaLevel;

    @Column()
    @JsonView(OfferView.GotJobInterview.class)
    private Boolean gotJobInterview;

    @Column(nullable = false, updatable = false)
    @CreationTimestamp
    private LocalDateTime createdAt;

    @Column(nullable = false)
    @UpdateTimestamp
    @JsonView(OfferView.LastUpdatedAt.class)
    private LocalDateTime lastUpdatedAt;

    @ManyToOne(optional = false)
    @JoinColumn(nullable = false)
    private User user;

    @ManyToOne(optional = false)
    @JoinColumn(nullable = false)
    @JsonView(OfferView.Company.class)
    private Company company;

    @OneToOne()
    @JsonView(OfferView.Application.class)
    private Application application;
}
