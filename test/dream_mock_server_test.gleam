//// Runs every test suite with the dream_test runner and measures the line
//// coverage of `src/`. The run fails when a test fails or when the
//// coverage is below 100%.

import config_mode_test
import dream_mock_server/compression_test
import dream_mock_server/internal/api_endpoints_test
import dream_mock_server/internal/built_in_endpoints_test
import dream_mock_server/internal/config_endpoint_test
import dream_mock_server/internal/message_test
import dream_mock_server/internal/mist_adapter_test
import dream_mock_server/internal/path_test
import dream_mock_server/internal/routes_test
import dream_mock_server/internal/standalone_runner_test
import dream_mock_server/internal/stream_endpoints_test
import dream_mock_server/views/api_view_test
import dream_mock_server/views/index_view_test
import dream_test/coverage.{json_path, minimum_percent, show_missing}
import dream_test/reporters/bdd.{color}
import dream_test/reporters/progress
import dream_test/runner.{
  default_timeout_ms, exit_on_failure, progress_reporter, results_reporters, run,
}
import features/mock_server_feature
import guides/failures_test
import guides/getting_started_test
import guides/readers_tests_test.{
  failures, getting_started, run_the_server, stand_in,
}
import guides/run_the_server_test
import guides/stand_in_test
import server_test
import snippets/integration_testing
import snippets_test
import standalone_test
import unread_body_test

pub fn main() {
  runner.new([
    api_view_test.tests(),
    index_view_test.tests(),
    compression_test.tests(),
    path_test.tests(),
    message_test.tests(),
    api_endpoints_test.tests(),
    built_in_endpoints_test.tests(),
    config_endpoint_test.tests(),
    stream_endpoints_test.tests(),
    routes_test.tests(),
    mist_adapter_test.tests(),
    standalone_runner_test.tests(),
    server_test.tests(),
    config_mode_test.tests(),
    unread_body_test.tests(),
    standalone_test.tests(),
    snippets_test.tests(),
    integration_testing.tests(),
    mock_server_feature.tests(),
    getting_started_test.tests(),
    failures_test.tests(),
    stand_in_test.tests(),
    getting_started(),
    failures(),
    stand_in(),
    run_the_server(),
    run_the_server_test.tests(),
  ])
  // The streaming endpoints sleep between chunks: /stream/slow takes about
  // ten seconds to read.
  |> default_timeout_ms(30_000)
  |> progress_reporter(progress.new())
  |> results_reporters([bdd.new() |> color()])
  |> runner.coverage(
    coverage.new()
    |> show_missing()
    |> minimum_percent(100.0)
    |> json_path("build/coverage/coverage.json"),
  )
  |> exit_on_failure()
  |> run()
}
