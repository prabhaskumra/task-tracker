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
import { Observable, map, combineLatest } from 'rxjs';
import { BehaviorSubject } from 'rxjs';

type TaskFilter = 'all' | 'completed' | 'pending';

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
  
  // Filter state
  private filterSubject = new BehaviorSubject<TaskFilter>('all');
  currentFilter$ = this.filterSubject.asObservable();
  
  // Observable of all tasks from service
  private allTasks$ = this.taskService.tasks$;
  
  // Filtered tasks based on current filter
  tasks$: Observable<TaskItem[]> = combineLatest([
    this.allTasks$,
    this.currentFilter$
  ]).pipe(
    map(([tasks, filter]) => {
      switch (filter) {
        case 'completed':
          return tasks.filter(t => t.isCompleted);
        case 'pending':
          return tasks.filter(t => !t.isCompleted);
        default:
          return tasks;
      }
    })
  );
  
  // Property for new task input
  newTaskTitle = '';
  
  // Computed stats observable (always shows all tasks stats)
  taskStats$: Observable<TaskStats> = this.allTasks$.pipe(
    map(tasks => ({
      total: tasks.length,
      completed: tasks.filter(t => t.isCompleted).length,
      pending: tasks.filter(t => !t.isCompleted).length
    }))
  );

  /**
   * Set the task filter
   */
  setFilter(filter: TaskFilter): void {
    this.filterSubject.next(filter);
  }

  /**
   * Check if a filter is currently active
   */
  isFilterActive(filter: TaskFilter): Observable<boolean> {
    return this.currentFilter$.pipe(
      map(current => current === filter)
    );
  }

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
   * Toggle task completion status (complete <-> incomplete)
   */
  toggleTaskCompletion(id: number): void {
    this.taskService.completeTask(id).subscribe({
      error: (error) => {
        console.error('Failed to toggle task completion:', error);
        alert('Failed to update task. Please try again.');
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
