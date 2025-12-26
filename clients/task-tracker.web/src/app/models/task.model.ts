export interface TaskItem {
  id: number;
  title: string;
  isCompleted: boolean;
}

export interface CreateTaskRequest {
  title: string;
}

