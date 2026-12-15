import { Routes } from '@angular/router';
import { Attendees } from './attendees/attendees';
import { Register } from './register/register';

export const routes: Routes = [
  { path: '', pathMatch: 'full', redirectTo: 'register' },
  { path: 'register', component: Register, title: 'Register - Docker Volumes Workshop' },
  { path: 'attendees', component: Attendees, title: 'Attendees - Docker Volumes Workshop' },
  { path: '**', redirectTo: 'register' },
];
