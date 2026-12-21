import dream_mock_server/server.{type ServerHandle, start_with_tls}
import gleam/otp/actor.{type StartError}

pub fn start_secure_mock(
  port: Int,
  certificate: String,
  key: String,
) -> Result(ServerHandle, StartError) {
  start_with_tls(port, certificate: certificate, key: key)
}
