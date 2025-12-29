import { Component, inject, OnInit } from '@angular/core';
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
import { LoadingService } from '../../services/loading.service';
import { TaskItem } from '../../models/task.model';
import { Observable, map, combineLatest } from 'rxjs';
import { BehaviorSubject } from 'rxjs';
import { SpinnerComponent } from '../spinner/spinner.component';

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
    MatTooltipModule,
    SpinnerComponent
  ],
  templateUrl: './home.component.html',
  styleUrl: './home.component.scss',
})
export class HomeComponent implements OnInit {
  private taskService = inject(TaskService);
  private loadingService = inject(LoadingService);
  
  // Expose loading state to template
  isLoading$ = this.loadingService.isLoading$;

  ngOnInit(): void {
    // Show spinner for initial task load
    this.loadingService.start();
    this.taskService.getTasks().subscribe({
      next: () => {
        this.loadingService.stop();
      },
      error: () => {
        this.loadingService.stop();
      }
    });
  }
  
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

    this.loadingService.start();
    this.taskService.addTask(title).subscribe({
      next: () => {
        this.loadingService.stop();
        this.newTaskTitle = ''; // Clear input after successful add
      },
      error: (error) => {
        this.loadingService.stop();
        console.error('Failed to add task:', error);
        alert('Failed to add task. Please try again.');
      }
    });
  }

  /**
   * Toggle task completion status (complete <-> incomplete)
   */
  toggleTaskCompletion(id: number): void {
    this.loadingService.start();
    this.taskService.completeTask(id).subscribe({
      next: () => {
        this.loadingService.stop();
      },
      error: (error) => {
        this.loadingService.stop();
        console.error('Failed to toggle task completion:', error);
        alert('Failed to update task. Please try again.');
      }
    });
  }

  /**
   * Delete a task
   */
  deleteTask(id: number): void {
    this.loadingService.start();
    this.taskService.deleteTask(id).subscribe({
      next: () => {
        this.loadingService.stop();
      },
      error: (error) => {
        this.loadingService.stop();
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
