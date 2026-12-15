import { HttpClient } from '@angular/common/http';
import { Injectable, inject, signal } from '@angular/core';
import { Observable } from 'rxjs';

/** One row from GET /api/registrations (the Spring Boot entity as JSON). */
export interface Registration {
  id: number;
  fullName: string;
  email: string;
  phone: string | null;
  company: string | null;
  sessionTrack: string;
  attachmentPath: string | null;
  servedBy: string | null;
  createdAt: string;
}

export interface NewRegistration {
  fullName: string;
  email: string;
  phone: string;
  company: string;
  sessionTrack: string;
}

/** Error body the API returns for 400, 409 and 413. */
export interface ApiError {
  error?: string;
  fields?: Record<string, string>;
}

/**
 * Talks to the Spring Boot API. All URLs are relative: in Docker, nginx
 * forwards /api and /files to the app container; with `ng serve`, the dev
 * server's proxy (proxy.conf.mjs) does the same.
 */
@Injectable({ providedIn: 'root' })
export class RegistrationService {
  private readonly http = inject(HttpClient);

  /** One-shot message shown on the attendee list after a successful registration. */
  readonly flash = signal<string | null>(null);

  list(): Observable<Registration[]> {
    return this.http.get<Registration[]>('/api/registrations');
  }

  count(): Observable<{ count: number; servedBy: string }> {
    return this.http.get<{ count: number; servedBy: string }>('/api/registrations/count');
  }

  tracks(): Observable<string[]> {
    return this.http.get<string[]>('/api/registrations/tracks');
  }

  /** Sends the form as multipart/form-data so an optional file can travel with it. */
  register(data: NewRegistration, attachment: File | null): Observable<Registration> {
    const body = new FormData();
    for (const [key, value] of Object.entries(data)) {
      body.append(key, value ?? '');
    }
    if (attachment) {
      body.append('attachment', attachment, attachment.name);
    }
    return this.http.post<Registration>('/api/registrations', body);
  }

  /** Link to a stored upload. The file itself lives in the "uploads" Docker volume. */
  fileUrl(storedName: string): string {
    return `/files/${encodeURIComponent(storedName)}`;
  }
}
