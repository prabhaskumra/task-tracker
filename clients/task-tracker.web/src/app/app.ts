import { Component, OnInit, inject } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { ToolbarComponent } from './components/toolbar/toolbar.component';
import { TourOverlayComponent } from './components/tour-overlay/tour-overlay.component';
import { TourService } from './services/tour.service';
import { MatDialog } from '@angular/material/dialog';
import { WelcomeDialogComponent } from './components/dialogs/welcome-dialog/welcome-dialog.component';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, ToolbarComponent, TourOverlayComponent],
  template: `
    <app-toolbar />
    <app-tour-overlay />
    <router-outlet />
  `,
  styles: [],
})
export class App implements OnInit {
  private tourService = inject(TourService);
  private dialog = inject(MatDialog);

  ngOnInit(): void {
    // Show welcome dialog for first-time users
    if (this.tourService.shouldShowTour()) {
      setTimeout(() => this.showWelcomeDialog(), 500);
    }
  }

  private showWelcomeDialog(): void {
    const dialogRef = this.dialog.open(WelcomeDialogComponent, {
      width: '400px',
      disableClose: false
    });

    dialogRef.afterClosed().subscribe(result => {
      if (result === 'start') {
        this.tourService.startTour();
      } else {
        // User skipped, mark as completed
        this.tourService.skipTour();
      }
    });
  }
}
