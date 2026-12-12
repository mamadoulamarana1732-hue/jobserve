package com.jobserv.job.Config;

import com.github.javafaker.Faker;
import com.jobserv.job.entity.*;
import com.jobserv.job.repository.*;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.NonNull;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import java.util.Random;

@Component
@AllArgsConstructor
public class DataLoaderConfig implements CommandLineRunner {
    private final UserRepository userRepository;
    private final StatusRepository statusRepository;
    private final PasswordEncoder passwordEncoder;
    private final CompanyRepository companyRepository;
    private final ApplicationRepository applicationRepository;
    private final OfferRepository offerRepository;

    @Override
    public void run(String @NonNull ... args) {
        createUsers();
        createStatus();
        createCompany();
        createApplication();
        createOffer();

    }
    public void createOffer() {
        if (0 == offerRepository.count()) {
            Faker faker = new Faker(Locale.of("fr"));
            Random random = new Random();

            List<User> users = userRepository.findAll();
            List<Company> companies = companyRepository.findAll();
            List<Application> applications = applicationRepository.findAll();

            if (users.isEmpty() || companies.isEmpty() || applications.isEmpty()) {
                return;
            }

            for (int i = 0; i < 50; i++) {
                Offer offer = new Offer();
                offer.setTitle(faker.job().title());
                offer.setRating(faker.number().numberBetween(1, 6));        // 1 à 5
                offer.setProbability(faker.number().numberBetween(0, 101)); // 0 à 100

                offer.setIsSpeculative(faker.bool().bool());
                offer.setHasConnection(faker.bool().bool());
                offer.setHasCorrectDiplomaLevel(faker.bool().bool());
                offer.setGotJobInterview(faker.bool().bool());

                offer.setUser(users.get(random.nextInt(users.size())));
                offer.setCompany(companies.get(random.nextInt(companies.size())));
                offer.setApplication(applications.get(random.nextInt(applications.size())));

                offerRepository.save(offer);
            }
            offerRepository.flush();
        }
    }
    public void createApplication() {
        if (0 == applicationRepository.count()) {
            Faker faker = new Faker(Locale.of("fr"));
            Random random = new Random();

            List<Status> statuses = statusRepository.findAll();
            if (statuses.isEmpty()) {
                return;
            }

            for (int i = 0; i < 15; i++) {
                Application application = new Application();

                Status status = statuses.get(random.nextInt(statuses.size()));
                application.setStatus(status);

                LocalDateTime createdAt = getRandomDate(faker, 0, 2);
                application.setCreatedAt(createdAt);

                LocalDateTime appliedForAt = createdAt.plusDays(random.nextInt(31));
                application.setAppliedForAt(appliedForAt);

                LocalDateTime lastUpdatedAt = appliedForAt.plusDays(random.nextInt(61));
                application.setLastUpdatedAt(lastUpdatedAt);

                applicationRepository.save(application);
            }
            applicationRepository.flush();
        }
    }
    public void createCompany() {
        if (0 == companyRepository.count()) {
            Faker faker = new Faker(Locale.of("fr"));
            Random random = new Random();
            List<User> users = userRepository.findAll();
            if (users.isEmpty()) {
                return;
            }

            for (int i = 0; i < 50; i++) {
                Company company = new Company();

                company.setName(faker.company().name());
                company.setCity(faker.address().city());
                User user = users.get(random.nextInt(users.size()));
                company.setUser(user);

                int yearBetween = LocalDate.now().getYear() - user.getCreatedAt().getYear();
                company.setCreatedAt(getRandomDate(faker, 0, Math.max(yearBetween, 1)));


                companyRepository.save(company);
            }
            companyRepository.flush();
        }
    }
    private void createStatus(){
        if(statusRepository.count() == 0){
            Faker faker = new Faker(Locale.of("fr"));
            for (int i = 0; i < 50; i++){
                Status status = new Status();
                status.setTitle(faker.job().title());
                statusRepository.save(status);
            }
            statusRepository.flush();
        }
    }

    private void createUsers() {
        if (userRepository.count() == 0) {
            Faker faker = new Faker(Locale.of("fr"));

            for (int i = 0; i < 25; i++) {
                User user = new User();
                user.setFirstname(faker.name().firstName());
                user.setLastname(faker.name().lastName());
                user.setUsername(faker.name().username());
                String email = faker.internet().emailAddress(
                        (user.getFirstname() + "." + user.getLastname()).toLowerCase());
                user.setEmail(email);
                user.setPassword(passwordEncoder.encode("123"));
                user.setCreatedAt(getRandomDate(faker, 0, 5));
                userRepository.save(user);
            }

            userRepository.flush();
        }
    }

    private LocalDateTime getRandomDate(Faker faker, int min, int max) {
        return new java.sql.Date(faker.date().birthday(min, max).getTime()).toLocalDate().atTime(0, 0);
    }
}