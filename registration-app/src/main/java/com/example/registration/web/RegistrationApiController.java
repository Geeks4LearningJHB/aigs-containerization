package com.example.registration.web;

import com.example.registration.model.Registration;
import com.example.registration.service.RegistrationService;
import com.example.registration.service.RegistrationService.DuplicateEmailException;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.BindException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * JSON API, used by the Angular frontend and by the lab scripts.
 *
 * From the shell (JSON, no file):
 *   curl -X POST localhost:8080/api/registrations -H 'Content-Type: application/json' \
 *        -d '{"fullName":"Thandi M","email":"thandi@example.com","sessionTrack":"Volumes deep dive"}'
 *
 * From the Angular form (multipart, optional file in the "attachment" part):
 *   curl -X POST localhost:8080/api/registrations -F fullName='Thandi M' \
 *        -F email=thandi@example.com -F sessionTrack='Volumes deep dive' -F attachment=@cv.pdf
 */
@RestController
@RequestMapping("/api/registrations")
public class RegistrationApiController {

    private final RegistrationService service;

    public RegistrationApiController(RegistrationService service) {
        this.service = service;
    }

    @GetMapping
    public List<Registration> list() {
        return service.all();
    }

    @GetMapping("/count")
    public Map<String, Object> count() {
        return Map.of("count", service.count(), "servedBy", service.hostname());
    }

    /** The session tracks the form offers, so the frontend and backend never disagree. */
    @GetMapping("/tracks")
    public List<String> tracks() {
        return RegistrationController.TRACKS;
    }

    @PostMapping(consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<Registration> create(@Valid @RequestBody RegistrationForm form) throws IOException {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.register(form, null));
    }

    /** Multipart variant used by the Angular form: fields plus an optional file. */
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<Registration> createWithFile(
            @Valid @ModelAttribute RegistrationForm form,
            @RequestPart(value = "attachment", required = false) MultipartFile attachment) throws IOException {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.register(form, attachment));
    }

    @ExceptionHandler(DuplicateEmailException.class)
    public ResponseEntity<Map<String, Object>> duplicate(DuplicateEmailException e) {
        return ResponseEntity.status(HttpStatus.CONFLICT)
                .body(Map.of("error", e.getMessage(), "fields", Map.of("email", e.getMessage())));
    }

    /** Covers both @RequestBody (MethodArgumentNotValidException) and @ModelAttribute validation. */
    @ExceptionHandler(BindException.class)
    public ResponseEntity<Map<String, Object>> invalid(BindException e) {
        Map<String, String> fields = new LinkedHashMap<>();
        for (FieldError fe : e.getBindingResult().getFieldErrors()) {
            fields.putIfAbsent(fe.getField(), fe.getDefaultMessage());
        }
        return ResponseEntity.badRequest().body(Map.of("error", "Please fix the highlighted fields", "fields", fields));
    }

    /** Wrong file type, from FileStorageService. */
    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> badFile(IllegalArgumentException e) {
        return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
    }
}
