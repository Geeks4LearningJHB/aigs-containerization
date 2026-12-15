package com.example.registration.web;

import com.example.registration.model.Registration;
import com.example.registration.service.FileStorageService;
import com.example.registration.service.RegistrationService;
import com.example.registration.service.RegistrationService.DuplicateEmailException;
import jakarta.validation.Valid;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.MediaTypeFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.io.IOException;
import java.util.List;

/** Server-rendered pages: the registration form and the list of attendees. */
@Controller
public class RegistrationController {

    static final List<String> TRACKS = List.of(
            "Docker fundamentals", "Volumes deep dive", "Compose in practice", "Kubernetes storage");

    private final RegistrationService service;
    private final FileStorageService storage;

    public RegistrationController(RegistrationService service, FileStorageService storage) {
        this.service = service;
        this.storage = storage;
    }

    @ModelAttribute
    void common(Model model) {
        model.addAttribute("tracks", TRACKS);
        model.addAttribute("hostname", service.hostname());
    }

    @GetMapping("/")
    public String form(Model model) {
        model.addAttribute("form", new RegistrationForm());
        model.addAttribute("count", service.count());
        return "register";
    }

    @PostMapping("/register")
    public String submit(@Valid @ModelAttribute("form") RegistrationForm form,
                         BindingResult binding,
                         @RequestParam(value = "attachment", required = false) MultipartFile attachment,
                         Model model,
                         RedirectAttributes redirect) {
        if (binding.hasErrors()) {
            model.addAttribute("count", service.count());
            return "register";
        }
        try {
            Registration saved = service.register(form, attachment);
            redirect.addFlashAttribute("success",
                    "Thanks " + saved.getFullName() + ", you are registered (#" + saved.getId() + ").");
            return "redirect:/registrations";
        } catch (DuplicateEmailException e) {
            binding.rejectValue("email", "duplicate", e.getMessage());
        } catch (IllegalArgumentException | IOException e) {
            model.addAttribute("error", e.getMessage());
        }
        model.addAttribute("count", service.count());
        return "register";
    }

    @GetMapping("/registrations")
    public String list(Model model) {
        model.addAttribute("registrations", service.all());
        model.addAttribute("uploadDir", storage.root().toString());
        return "registrations";
    }

    @GetMapping("/files/{name}")
    public ResponseEntity<Resource> file(@PathVariable String name) throws IOException {
        Resource resource = storage.load(name);
        if (resource == null) {
            return ResponseEntity.notFound().build();
        }
        MediaType type = MediaTypeFactory.getMediaType(resource).orElse(MediaType.APPLICATION_OCTET_STREAM);
        return ResponseEntity.ok()
                .contentType(type)
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + name + "\"")
                .body(resource);
    }
}
