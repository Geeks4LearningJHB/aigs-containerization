package com.example.registration.web;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.multipart.MaxUploadSizeExceededException;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.io.IOException;

/**
 * Multipart parsing happens before a controller is chosen, so the "file too
 * large" error has to be handled globally rather than inside a controller.
 * API callers (the Angular app) get JSON with status 413; the server-rendered
 * form gets a redirect with a message.
 */
@ControllerAdvice
public class UploadErrorHandler {

    private static final String MESSAGE = "That file is too large (max 5 MB).";

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public ModelAndView tooBig(HttpServletRequest request, HttpServletResponse response,
                               RedirectAttributes redirect) throws IOException {
        if (request.getRequestURI().startsWith("/api/")) {
            response.setStatus(HttpServletResponse.SC_REQUEST_ENTITY_TOO_LARGE);
            response.setContentType(MediaType.APPLICATION_JSON_VALUE);
            response.getWriter().write("{\"error\":\"" + MESSAGE + "\"}");
            return new ModelAndView();   // empty = response already written
        }
        redirect.addFlashAttribute("error", MESSAGE);
        return new ModelAndView("redirect:/");
    }
}
