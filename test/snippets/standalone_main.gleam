//// Doc comment: standalone.main

import gleam/erlang/process.{type Pid, spawn_unlinked}
import standalone.{main}

/// Runs the mock server on port 3004 in a new process. Kill the process to
/// stop the server.
pub fn start_in_background() -> Pid {
  spawn_unlinked(main)
}
