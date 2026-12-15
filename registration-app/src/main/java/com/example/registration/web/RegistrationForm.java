package com.example.registration.web;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/** What the HTML form and the JSON API accept. */
public class RegistrationForm {

    @NotBlank(message = "Please enter your full name")
    @Size(max = 120)
    private String fullName;

    @NotBlank(message = "Please enter your email")
    @Email(message = "That does not look like an email address")
    @Size(max = 200)
    private String email;

    @Pattern(regexp = "^$|^[+0-9 ()-]{7,30}$", message = "Use digits, spaces, + ( ) or -")
    private String phone;

    @Size(max = 120)
    private String company;

    @NotBlank(message = "Pick a session track")
    private String sessionTrack;

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getCompany() { return company; }
    public void setCompany(String company) { this.company = company; }

    public String getSessionTrack() { return sessionTrack; }
    public void setSessionTrack(String sessionTrack) { this.sessionTrack = sessionTrack; }
}
