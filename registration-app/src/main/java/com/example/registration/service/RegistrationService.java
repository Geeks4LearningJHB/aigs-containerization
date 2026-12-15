package com.example.registration.service;

import com.example.registration.model.Registration;
import com.example.registration.repo.RegistrationRepository;
import com.example.registration.web.RegistrationForm;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.net.InetAddress;
import java.util.List;
import java.util.Locale;

@Service
public class RegistrationService {

    private final RegistrationRepository repository;
    private final FileStorageService storage;
    private final String hostname;

    public RegistrationService(RegistrationRepository repository, FileStorageService storage) {
        this.repository = repository;
        this.storage = storage;
        this.hostname = resolveHostname();
    }

    @Transactional
    public Registration register(RegistrationForm form, MultipartFile attachment) throws IOException {
        String email = form.getEmail().trim().toLowerCase(Locale.ROOT);
        if (repository.existsByEmailIgnoreCase(email)) {
            throw new DuplicateEmailException(email);
        }
        Registration r = new Registration();
        r.setFullName(form.getFullName().trim());
        r.setEmail(email);
        r.setPhone(blankToNull(form.getPhone()));
        r.setCompany(blankToNull(form.getCompany()));
        r.setSessionTrack(form.getSessionTrack());
        r.setAttachmentPath(storage.store(attachment));
        r.setServedBy(hostname);
        return repository.save(r);
    }

    @Transactional(readOnly = true)
    public List<Registration> all() {
        return repository.findAllByOrderByCreatedAtDesc();
    }

    @Transactional(readOnly = true)
    public long count() {
        return repository.count();
    }

    public String hostname() {
        return hostname;
    }

    private static String blankToNull(String s) {
        return (s == null || s.isBlank()) ? null : s.trim();
    }

    private static String resolveHostname() {
        String env = System.getenv("HOSTNAME");
        if (env != null && !env.isBlank()) {
            return env;
        }
        try {
            return InetAddress.getLocalHost().getHostName();
        } catch (Exception e) {
            return "unknown";
        }
    }

    public static class DuplicateEmailException extends RuntimeException {
        public DuplicateEmailException(String email) {
            super("The email " + email + " is already registered");
        }
    }
}
