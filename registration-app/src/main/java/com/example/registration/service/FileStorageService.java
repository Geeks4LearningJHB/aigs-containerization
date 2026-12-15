package com.example.registration.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.net.MalformedURLException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

/**
 * Stores uploaded files on the local filesystem at app.upload-dir.
 *
 * In Docker that directory is /app/uploads, which compose.yaml mounts as the
 * named volume "uploads". Without the volume, every upload would vanish the
 * moment the container is removed.
 */
@Service
public class FileStorageService {

    private static final Logger log = LoggerFactory.getLogger(FileStorageService.class);
    private static final Set<String> ALLOWED = Set.of("pdf", "png", "jpg", "jpeg");

    private final Path root;

    public FileStorageService(@Value("${app.upload-dir}") String uploadDir) throws IOException {
        this.root = Path.of(uploadDir).toAbsolutePath().normalize();
        Files.createDirectories(root);
        log.info("Uploads are stored in {} (writable: {})", root, Files.isWritable(root));
    }

    /** Saves the file and returns its stored name, or null when no file was sent. */
    public String store(MultipartFile file) throws IOException {
        if (file == null || file.isEmpty()) {
            return null;
        }
        String original = StringUtils.cleanPath(
                file.getOriginalFilename() == null ? "file" : file.getOriginalFilename());
        String ext = StringUtils.getFilenameExtension(original);
        ext = ext == null ? "" : ext.toLowerCase(Locale.ROOT);
        if (!ALLOWED.contains(ext)) {
            throw new IllegalArgumentException("Only PDF, PNG or JPG files are accepted");
        }
        String storedName = UUID.randomUUID() + "." + ext;
        Path target = root.resolve(storedName).normalize();
        if (!target.getParent().equals(root)) {
            throw new IllegalArgumentException("Invalid file name");
        }
        try (InputStream in = file.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        }
        log.info("Stored upload {} ({} bytes)", target, file.getSize());
        return storedName;
    }

    public Resource load(String storedName) throws MalformedURLException {
        Path file = root.resolve(storedName).normalize();
        if (!file.getParent().equals(root) || !Files.exists(file)) {
            return null;
        }
        return new UrlResource(file.toUri());
    }

    public Path root() {
        return root;
    }
}
