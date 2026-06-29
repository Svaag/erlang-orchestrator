defmodule ErlangOrchestratorWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :erlang_orchestrator

  socket "/live", Phoenix.LiveView.Socket

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]
  plug CORSPlug
  plug Plug.Parsers, parsers: [:urlencoded, :multipart, :json], json_decoder: Jason
  plug Plug.MethodOverride
  plug Plug.Head
  plug ErlangOrchestratorWeb.Router
end
