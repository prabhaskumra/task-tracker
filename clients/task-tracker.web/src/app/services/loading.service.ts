import { Injectable } from '@angular/core';
import { BehaviorSubject, Observable } from 'rxjs';

@Injectable({
  providedIn: 'root'
})
export class LoadingService {
  private loadingSubject = new BehaviorSubject<boolean>(false);
  
  /**
   * Observable that emits the current loading state
   */
  public isLoading$: Observable<boolean> = this.loadingSubject.asObservable();

  /**
   * Start the loading spinner
   */
  start(): void {
    this.loadingSubject.next(true);
  }

  /**
   * Stop the loading spinner
   */
  stop(): void {
    this.loadingSubject.next(false);
  }
}

