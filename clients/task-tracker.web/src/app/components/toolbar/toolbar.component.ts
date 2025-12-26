import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatMenuModule } from '@angular/material/menu';
import { ThemeService } from '../../services/theme.service';
import { TourService } from '../../services/tour.service';

interface ThemeOption {
  value: string;
  label: string;
  primaryColor: string;
  accentColor: string;
}

@Component({
  selector: 'app-toolbar',
  imports: [
    CommonModule,
    MatToolbarModule,
    MatButtonModule,
    MatIconModule,
    MatMenuModule
  ],
  templateUrl: './toolbar.component.html',
  styleUrl: './toolbar.component.scss',
})
export class ToolbarComponent {
  private themeService = inject(ThemeService);
  private tourService = inject(TourService);

  themes: ThemeOption[] = [
    { value: 'rose-red', label: 'Rose & Red', primaryColor: '#ff0844', accentColor: '#dc143c' },
    { value: 'azure-blue', label: 'Azure & Blue', primaryColor: '#007bff', accentColor: '#0056b3' },
    { value: 'magenta-violet', label: 'Magenta & Violet', primaryColor: '#9c27b0', accentColor: '#7b1fa2' },
    { value: 'cyan-orange', label: 'Cyan & Orange', primaryColor: '#00bcd4', accentColor: '#ff9800' }
  ];

  currentTheme$ = this.themeService.currentTheme$;

  selectTheme(theme: string): void {
    this.themeService.setTheme(theme);
  }

  startTour(): void {
    this.tourService.resetTour();
    this.tourService.startTour();
  }
}
