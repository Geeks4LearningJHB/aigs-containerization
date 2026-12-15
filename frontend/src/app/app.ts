import { Component, inject, signal } from '@angular/core';
import { NavigationEnd, Router, RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { filter } from 'rxjs';
import { RegistrationService } from './registration.service';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, RouterLink, RouterLinkActive],
  templateUrl: './app.html',
})
export class App {
  private readonly api = inject(RegistrationService);

  /** How many attendees, and which app container answered: refreshed on every page change. */
  readonly count = signal<number | null>(null);
  readonly servedBy = signal<string | null>(null);

  constructor() {
    inject(Router)
      .events.pipe(filter((e) => e instanceof NavigationEnd))
      .subscribe(() => this.refresh());
  }

  private refresh(): void {
    this.api.count().subscribe({
      next: (c) => {
        this.count.set(c.count);
        this.servedBy.set(c.servedBy);
      },
      error: () => this.servedBy.set(null),
    });
  }
}
