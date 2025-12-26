import { Component, inject } from '@angular/core';
import { MatDialogModule, MatDialogRef } from '@angular/material/dialog';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';

@Component({
  selector: 'app-welcome-dialog',
  imports: [MatDialogModule, MatButtonModule, MatIconModule],
  templateUrl: './welcome-dialog.component.html',
  styleUrl: './welcome-dialog.component.scss',
})
export class WelcomeDialogComponent {
  private dialogRef = inject(MatDialogRef<WelcomeDialogComponent>);

  startTour(): void {
    this.dialogRef.close('start');
  }

  skip(): void {
    this.dialogRef.close('skip');
  }
}
