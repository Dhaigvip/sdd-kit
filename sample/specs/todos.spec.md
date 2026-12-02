# To-dos

Version: 0.1.0
Status: Approved

An HTTP API that keeps one list of to-dos. A client can add to-dos, see them, mark them done and delete them. The list
is kept in memory, so it is empty again after the service restarts.

## Change log

- 0.1.0 (2026-12-02): First version: TODO-001 to TODO-005.

## Requirements

### TODO-001 A client can add a to-do

When a client sends `POST /todos` with a title, the system adds an open to-do with that title and returns it with
status 201: its id, its title and `done: false`.

### TODO-002 A to-do needs a title

When a client adds a to-do whose title is missing, empty or only spaces, the system returns status 400 and adds
nothing.

### TODO-003 A client can see all to-dos

When a client sends `GET /todos`, the system returns every to-do, each with its id, title and whether it is done, in
the order they were added.

### TODO-004 A client can mark a to-do done

When a client sends `POST /todos/{id}/done`, the system marks that to-do done and returns it. When no to-do has that
id, the system returns status 404.

### TODO-005 A client can delete a to-do

When a client sends `DELETE /todos/{id}`, the system removes that to-do and returns status 204, and it is no longer
returned by `GET /todos`. When no to-do has that id, the system returns status 404.
