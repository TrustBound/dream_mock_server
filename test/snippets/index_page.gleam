//// Doc comment: index_view.format_index

import dream_mock_server/views/index_view.{format_index}

/// The info page of `GET /`. The first line is
/// `Mock Server - Testing & Demo Endpoints`.
pub fn index_page() -> String {
  format_index()
}
