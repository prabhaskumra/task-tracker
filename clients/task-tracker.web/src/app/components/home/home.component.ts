import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { MatCardModule } from '@angular/material/card';
import { MatButtonModule } from '@angular/material/button';
import { MatInputModule } from '@angular/material/input';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatIconModule } from '@angular/material/icon';
import { MatBadgeModule } from '@angular/material/badge';
import { MatTooltipModule } from '@angular/material/tooltip';
import { TaskService } from '../../services/task.service';
import { TaskItem } from '../../models/task.model';
import { Observable, map } from 'rxjs';

interface TaskStats {
  total: number;
  completed: number;
  pending: number;
}

@Component({
  selector: 'app-home',
  imports: [
    CommonModule,
    FormsModule,
    MatCardModule,
    MatButtonModule,
    MatInputModule,
    MatFormFieldModule,
    MatIconModule,
    MatBadgeModule,
    MatTooltipModule
  ],
  templateUrl: './home.component.html',
  styleUrl: './home.component.scss',
})
export class HomeComponent {
  private taskService = inject(TaskService);
  
  // Observable of tasks from service
  tasks$ = this.taskService.tasks$;
  
  // Property for new task input
  newTaskTitle = '';
  
  // Computed stats observable
  taskStats$: Observable<TaskStats> = this.tasks$.pipe(
    map(tasks => ({
      total: tasks.length,
      completed: tasks.filter(t => t.isCompleted).length,
      pending: tasks.filter(t => !t.isCompleted).length
    }))
  );

  /**
   * Add a new task
   */
  addTask(): void {
    const title = this.newTaskTitle.trim();
    if (!title) {
      return;
    }

    this.taskService.addTask(title).subscribe({
      next: () => {
        this.newTaskTitle = ''; // Clear input after successful add
      },
      error: (error) => {
        console.error('Failed to add task:', error);
        alert('Failed to add task. Please try again.');
      }
    });
  }

  /**
   * Mark a task as complete
   */
  completeTask(id: number): void {
    this.taskService.completeTask(id).subscribe({
      error: (error) => {
        console.error('Failed to complete task:', error);
        alert('Failed to complete task. Please try again.');
      }
    });
  }

  /**
   * Delete a task
   */
  deleteTask(id: number): void {
    this.taskService.deleteTask(id).subscribe({
      error: (error) => {
        console.error('Failed to delete task:', error);
        alert('Failed to delete task. Please try again.');
      }
    });
  }

  /**
   * Track by function for ngFor performance
   */
  trackByTaskId(index: number, task: TaskItem): number {
    return task.id;
  }
}
