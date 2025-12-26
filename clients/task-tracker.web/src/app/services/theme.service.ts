import { Injectable } from '@angular/core';
import { BehaviorSubject, Observable } from 'rxjs';

@Injectable({
  providedIn: 'root'
})
export class ThemeService {
  private readonly THEME_STORAGE_KEY = 'selected-theme';
  private readonly DEFAULT_THEME = 'azure-blue';
  
  private themeSubject: BehaviorSubject<string>;
  public currentTheme$: Observable<string>;

  constructor() {
    // Load theme from localStorage or use default
    const savedTheme = localStorage.getItem(this.THEME_STORAGE_KEY) || this.DEFAULT_THEME;
    this.themeSubject = new BehaviorSubject<string>(savedTheme);
    this.currentTheme$ = this.themeSubject.asObservable();
    
    // Apply the theme on initialization
    this.applyTheme(savedTheme);
  }

  /**
   * Set and apply a new theme
   */
  setTheme(theme: string): void {
    localStorage.setItem(this.THEME_STORAGE_KEY, theme);
    this.applyTheme(theme);
    this.themeSubject.next(theme);
  }

  /**
   * Get the current theme value
   */
  getCurrentTheme(): string {
    return this.themeSubject.value;
  }

  /**
   * Apply theme by adding/removing body class
   */
  private applyTheme(theme: string): void {
    const body = document.body;
    
    // Remove all theme classes
    body.classList.forEach(className => {
      if (className.startsWith('theme-')) {
        body.classList.remove(className);
      }
    });
    
    // Add new theme class
    body.classList.add(`theme-${theme}`);
  }
}

