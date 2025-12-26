import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { BehaviorSubject, Observable, tap, catchError, of } from 'rxjs';
import { TaskItem, CreateTaskRequest } from '../models/task.model';
import { environment } from '../../environments/environment';

@Injectable({
  providedIn: 'root'
})
export class TaskService {
  private http = inject(HttpClient);
  private tasksSubject = new BehaviorSubject<TaskItem[]>([]);
  private clientId: string;
  
  public tasks$ = this.tasksSubject.asObservable();

  constructor() {
    // Get or create client ID from localStorage
    this.clientId = this.getOrCreateClientId();
    this.loadTasks();
  }

  /**
   * Get or create a unique client ID stored in localStorage
   */
  private getOrCreateClientId(): string {
    const storageKey = 'task-tracker-client-id';
    let clientId = localStorage.getItem(storageKey);
    
    if (!clientId) {
      clientId = this.generateUUID();
      localStorage.setItem(storageKey, clientId);
    }
    
    return clientId;
  }

  /**
   * Generate a simple UUID v4
   */
  private generateUUID(): string {
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
      const r = Math.random() * 16 | 0;
      const v = c === 'x' ? r : (r & 0x3 | 0x8);
      return v.toString(16);
    });
  }

  /**
   * Get HTTP headers with client ID
   */
  private getHeaders(): HttpHeaders {
    return new HttpHeaders({
      'X-Client-ID': this.clientId
    });
  }

  /**
   * GET /tasks - Fetch all tasks from the backend
   */
  getTasks(): Observable<TaskItem[]> {
    return this.http.get<TaskItem[]>(environment.apiUrl, { headers: this.getHeaders() }).pipe(
      tap(tasks => {
        this.tasksSubject.next(tasks);
      }),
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
    
    return this.http.post<TaskItem>(environment.apiUrl, request, { headers: this.getHeaders() }).pipe(
      tap(() => {
        this.loadTasks();
      }),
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
    const url = `${environment.apiUrl}/${id}/complete`;
    
    return this.http.put<void>(url, {}, { headers: this.getHeaders() }).pipe(
      tap(() => {
        this.loadTasks();
      }),
      catchError(error => {
        console.error('Error completing task:', error);
        throw error;
      })
    );
  }

  /**
   * DELETE /tasks/{id} - Delete a task
   */
  deleteTask(id: number): Observable<void> {
    const url = `${environment.apiUrl}/${id}`;
    
    return this.http.delete<void>(url, { headers: this.getHeaders() }).pipe(
      tap(() => {
        this.loadTasks();
      }),
      catchError(error => {
        console.error('Error deleting task:', error);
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

