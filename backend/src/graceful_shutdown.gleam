import gleam/io

@external(erlang, "init", "stop")
fn init_stop() -> Nil

pub fn stop_soon() {
  io.println("Shutting down...")
  init_stop()
}
