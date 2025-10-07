## API Documentation

All endpoints expect and return JSON. Authentication uses JWT via the `Authorization` header with the format: `Bearer <token>`.

### Auth

- POST `/login`
  - Description: Sign in with email and password to receive a JWT.
  - Request Body:
    - `email` (string, required)
    - `password` (string, required)
  - Responses:
    - 200 OK: `{ user: { id, name, email, role }, token }`
    - 401 Unauthorized: `{ error: 'Invalid credentials' }`

### Projects

- GET `/projects`
  - Auth: required
  - Behavior:
    - Admin: paginated list of all projects
    - Manager: paginated list of projects where they are `manager`
    - Employee: list of unique projects from their assigned tasks (manual pagination included in response)
  - Response 200:
    - `{ projects: [ ... ], pagination: { current_page, total_pages, total_entries } }`

- GET `/projects/:id`
  - Auth: required
  - Response 200: Project with relations `tasks.assignee` and `manager`

- POST `/projects`
  - Auth: manager only
  - Body (JSON): `{ project: { name, description, status } }`
  - Responses:
    - 201 Created: project JSON (with `manager_id` set to current user)
    - 401 Unauthorized: `{ error: 'Not Authorized' }`
    - 422 Unprocessable Entity: validation errors

- PATCH `/projects/:id`
  - Auth: manager only
  - Body: `{ project: { name?, description?, status? } }`
  - Responses: 200 OK with updated project, 401, or 422

- DELETE `/projects/:id`
  - Auth: required (controller does not enforce role, but requires valid JWT)
  - Response: 204 No Content or 200 OK

### Tasks

- GET `/tasks`
  - Auth: required
  - Behavior:
    - Admin: paginated tasks across all projects
    - Manager: paginated tasks only for projects they manage
    - Employee: paginated tasks where they are the assignee
  - Response 200: `{ tasks: [ ... ], pagination: { current_page, total_pages, total_entries } }`

- GET `/tasks/:id`
  - Auth: required
  - Authorization:
    - Admin: allowed
    - Manager: allowed if they manage the task's project
    - Employee: allowed if they are the assignee
  - Responses:
    - 200 OK: task JSON including `project` and `assignee`
    - 401 Unauthorized: `{ error: 'Not Authorized' }`

- POST `/tasks`
  - Auth: manager only and must be manager of the given project
  - Body: `{ project_id, task: { title, assignee_id, status, due_date, priority } }`
  - Responses:
    - 201 Created: created task with relations
    - 401 Unauthorized: not a manager or not manager of the project
    - 422 Unprocessable Entity: validation errors or duplicate title within project

- PATCH `/tasks/:id`
  - Auth: manager only
  - Body: `{ task: { title?, assignee_id?, status?, due_date?, priority? } }`
  - Responses: 200 OK, 401, 422

- DELETE `/tasks/:id`
  - Auth: manager only
  - Response 200 OK: `{ message: 'Task deleted successfully.' }`

### Common Errors

- 401 Unauthorized: `{ error: 'Not Authorized' }` when JWT is missing/invalid or role check fails.


