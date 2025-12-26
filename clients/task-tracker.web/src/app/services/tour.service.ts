import { Injectable } from '@angular/core';
import { BehaviorSubject, Observable } from 'rxjs';

export interface TourStep {
  id: string;
  targetId: string;
  title: string;
  message: string;
  position?: 'top' | 'bottom' | 'left' | 'right';
}

@Injectable({
  providedIn: 'root'
})
export class TourService {
  private readonly TOUR_STORAGE_KEY = 'task-tracker-tour-completed';
  
  private tourActiveSubject = new BehaviorSubject<boolean>(false);
  private currentStepSubject = new BehaviorSubject<TourStep | null>(null);
  
  public tourActive$ = this.tourActiveSubject.asObservable();
  public currentStep$ = this.currentStepSubject.asObservable();

  private tourSteps: TourStep[] = [
    {
      id: 'add-task',
      targetId: 'tour-add-task-input',
      title: 'Add Your First Task',
      message: 'Start here! Type your task and click Add to create your first task.',
      position: 'bottom'
    }
  ];

  private currentStepIndex = 0;

  /**
   * Check if user has completed the tour
   */
  hasCompletedTour(): boolean {
    return localStorage.getItem(this.TOUR_STORAGE_KEY) === 'true';
  }

  /**
   * Check if tour should be shown (first time user)
   */
  shouldShowTour(): boolean {
    return !this.hasCompletedTour();
  }

  /**
   * Start the tour
   */
  startTour(): void {
    this.currentStepIndex = 0;
    this.tourActiveSubject.next(true);
    this.showCurrentStep();
  }

  /**
   * Go to next step
   */
  nextStep(): void {
    this.currentStepIndex++;
    if (this.currentStepIndex >= this.tourSteps.length) {
      this.completeTour();
    } else {
      this.showCurrentStep();
    }
  }

  /**
   * Skip the tour
   */
  skipTour(): void {
    this.completeTour();
  }

  /**
   * Complete the tour and save to localStorage
   */
  private completeTour(): void {
    localStorage.setItem(this.TOUR_STORAGE_KEY, 'true');
    this.tourActiveSubject.next(false);
    this.currentStepSubject.next(null);
    this.currentStepIndex = 0;
  }

  /**
   * Reset tour (for testing or help button)
   */
  resetTour(): void {
    localStorage.removeItem(this.TOUR_STORAGE_KEY);
  }

  /**
   * Show current step
   */
  private showCurrentStep(): void {
    if (this.currentStepIndex < this.tourSteps.length) {
      this.currentStepSubject.next(this.tourSteps[this.currentStepIndex]);
    }
  }

  /**
   * Get current step
   */
  getCurrentStep(): TourStep | null {
    return this.currentStepSubject.value;
  }

  /**
   * Check if tour is active
   */
  isTourActive(): boolean {
    return this.tourActiveSubject.value;
  }
}

