import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { BehaviorSubject, Observable, tap, catchError, of } from 'rxjs';
import { TaskItem, CreateTaskRequest } from '../models/task.model';
import { environment } from '../../environments/environment.development';

@Injectable({
  providedIn: 'root'
})
export class TaskService {
  private http = inject(HttpClient);
  private tasksSubject = new BehaviorSubject<TaskItem[]>([]);
  
  public tasks$ = this.tasksSubject.asObservable();

  constructor() {
    this.loadTasks();
  }

  /**
   * GET /tasks - Fetch all tasks from the backend
   */
  getTasks(): Observable<TaskItem[]> {
    return this.http.get<TaskItem[]>(environment.apiUrl).pipe(
      tap(tasks => this.tasksSubject.next(tasks)),
      catchError(error => {
        console.error('Error fetching tasks:', error);
        return of([]);
      })
    );
  }

  /**
   * POST /tasks - Add a new task
   */
  addTask(title: string): Observable<TaskItem> {
    const request: CreateTaskRequest = { title };
    
    return this.http.post<TaskItem>(environment.apiUrl, request).pipe(
      tap(() => this.loadTasks()), // Refresh the list after adding
      catchError(error => {
        console.error('Error adding task:', error);
        throw error;
      })
    );
  }

  /**
   * PUT /tasks/{id}/complete - Mark a task as complete
   */
  completeTask(id: number): Observable<void> {
    return this.http.put<void>(`${environment.apiUrl}/${id}/complete`, {}).pipe(
      tap(() => this.loadTasks()), // Refresh the list after completing
      catchError(error => {
        console.error('Error completing task:', error);
        throw error;
      })
    );
  }

  /**
   * Private method to reload tasks and update the BehaviorSubject
   */
  private loadTasks(): void {
    this.getTasks().subscribe();
  }
}

