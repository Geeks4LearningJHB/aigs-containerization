import { HttpErrorResponse } from '@angular/common/http';
import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { ApiError, RegistrationService } from '../registration.service';

const MAX_BYTES = 5 * 1024 * 1024;
const ALLOWED = ['pdf', 'png', 'jpg', 'jpeg'];

@Component({
  selector: 'app-register',
  imports: [ReactiveFormsModule],
  templateUrl: './register.html',
})
export class Register {
  private readonly api = inject(RegistrationService);
  private readonly router = inject(Router);
  private readonly fb = inject(FormBuilder).nonNullable;

  readonly tracks = signal<string[]>([]);
  readonly file = signal<File | null>(null);
  readonly fileError = signal<string | null>(null);
  readonly serverError = signal<string | null>(null);
  readonly saving = signal(false);

  readonly form = this.fb.group({
    fullName: ['', [Validators.required, Validators.maxLength(120)]],
    email: ['', [Validators.required, Validators.email, Validators.maxLength(200)]],
    phone: ['', [Validators.pattern(/^[+0-9 ()-]{7,30}$/)]],
    company: ['', [Validators.maxLength(120)]],
    sessionTrack: ['', [Validators.required]],
  });

  constructor() {
    this.api.tracks().subscribe({
      next: (t) => this.tracks.set(t),
      error: () => this.serverError.set('Could not reach the API. Is the app container running?'),
    });
  }

  /** True when a field should show its error: after the user touched it or pressed Register. */
  invalid(name: keyof typeof this.form.controls): boolean {
    const c = this.form.controls[name];
    return c.invalid && (c.touched || c.dirty);
  }

  onFile(event: Event): void {
    const input = event.target as HTMLInputElement;
    const f = input.files?.[0] ?? null;
    this.fileError.set(null);
    if (!f) {
      this.file.set(null);
      return;
    }
    const ext = f.name.split('.').pop()?.toLowerCase() ?? '';
    if (!ALLOWED.includes(ext)) {
      this.fileError.set('Only PDF, PNG or JPG files are accepted.');
    } else if (f.size > MAX_BYTES) {
      this.fileError.set('That file is too large (max 5 MB).');
    }
    this.file.set(this.fileError() ? null : f);
    if (this.fileError()) input.value = '';
  }

  submit(): void {
    this.form.markAllAsTouched();
    if (this.form.invalid || this.fileError()) return;

    this.saving.set(true);
    this.serverError.set(null);
    this.api.register(this.form.getRawValue(), this.file()).subscribe({
      next: (saved) => {
        this.api.flash.set(`Thanks ${saved.fullName}, you are registered (#${saved.id}).`);
        this.router.navigateByUrl('/attendees');
      },
      error: (err: HttpErrorResponse) => {
        this.saving.set(false);
        this.applyServerErrors(err);
      },
    });
  }

  private applyServerErrors(err: HttpErrorResponse): void {
    const body = (err.error ?? {}) as ApiError;
    for (const [field, message] of Object.entries(body.fields ?? {})) {
      const control = this.form.get(field);
      control?.setErrors({ server: message });
      control?.markAsTouched();
    }
    if (err.status === 0) {
      this.serverError.set('Could not reach the API. Is the app container running?');
    } else if (!body.fields) {
      this.serverError.set(body.error ?? `Something went wrong (HTTP ${err.status}).`);
    }
  }
}
