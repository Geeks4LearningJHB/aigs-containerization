import { DatePipe } from '@angular/common';
import { Component, OnDestroy, inject, signal } from '@angular/core';
import { Registration, RegistrationService } from '../registration.service';

@Component({
  selector: 'app-attendees',
  imports: [DatePipe],
  templateUrl: './attendees.html',
})
export class Attendees implements OnDestroy {
  protected readonly api = inject(RegistrationService);

  readonly rows = signal<Registration[]>([]);
  readonly loading = signal(true);
  readonly error = signal<string | null>(null);
  /** Taken once, then cleared, so it shows only right after registering. */
  readonly flash = signal(this.api.flash());

  constructor() {
    this.api.flash.set(null);
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.error.set(null);
    this.api.list().subscribe({
      next: (rows) => {
        this.rows.set(rows);
        this.loading.set(false);
      },
      error: () => {
        this.error.set('Could not load attendees. Is the app container running?');
        this.loading.set(false);
      },
    });
  }

  ngOnDestroy(): void {
    this.flash.set(null);
  }
}
