package com.example.registration.repo;

import com.example.registration.model.Registration;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface RegistrationRepository extends JpaRepository<Registration, Long> {

    boolean existsByEmailIgnoreCase(String email);

    List<Registration> findAllByOrderByCreatedAtDesc();
}
