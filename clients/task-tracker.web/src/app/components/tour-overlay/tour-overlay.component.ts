import { Component, inject, OnInit, OnDestroy, ChangeDetectorRef } from '@angular/core';
import { CommonModule } from '@angular/common';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { TourService, TourStep } from '../../services/tour.service';
import { Subscription } from 'rxjs';

@Component({
  selector: 'app-tour-overlay',
  imports: [CommonModule, MatButtonModule, MatIconModule],
  templateUrl: './tour-overlay.component.html',
  styleUrl: './tour-overlay.component.scss',
})
export class TourOverlayComponent implements OnInit, OnDestroy {
  private tourService = inject(TourService);
  private cdr = inject(ChangeDetectorRef);
  private subscription = new Subscription();

  currentStep: TourStep | null = null;
  targetElement: HTMLElement | null = null;
  spotlightPosition = { top: 0, left: 0, width: 0, height: 0 };
  tooltipPosition = { top: 0, left: 0 };

  ngOnInit(): void {
    this.subscription.add(
      this.tourService.currentStep$.subscribe(step => {
        setTimeout(() => {
          this.currentStep = step;
          if (step) {
            this.positionSpotlight();
          }
          this.cdr.detectChanges();
        });
      })
    );
  }

  ngOnDestroy(): void {
    this.subscription.unsubscribe();
  }

  private positionSpotlight(): void {
    if (!this.currentStep) return;

    const element = document.getElementById(this.currentStep.targetId);
    if (!element) return;

    this.targetElement = element;
    const rect = element.getBoundingClientRect();
    const padding = 8;

    this.spotlightPosition = {
      top: rect.top - padding,
      left: rect.left - padding,
      width: rect.width + padding * 2,
      height: rect.height + padding * 2
    };

    // Position tooltip below the spotlight
    this.tooltipPosition = {
      top: rect.bottom + 20,
      left: rect.left + rect.width / 2
    };
  }

  next(): void {
    this.tourService.nextStep();
  }

  skip(): void {
    this.tourService.skipTour();
  }
}
