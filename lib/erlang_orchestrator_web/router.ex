defmodule ErlangOrchestratorWeb.Router do
  use Phoenix.Router

  import Phoenix.LiveView.Router

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :browser do
    plug :accepts, ["html"]
  end

  scope "/", ErlangOrchestratorWeb do
    pipe_through :browser

    live "/", DashboardLive, :index
    live "/loops", LoopsLive, :index
  end

  scope "/api/v1", ErlangOrchestratorWeb do
    pipe_through :api

    post "/signals", SignalController, :create
    post "/trace", TraceController, :create
    post "/trace/batch", TraceController, :batch
    post "/handoffs/:id/updates", HandoffController, :update
    post "/approvals", ApprovalController, :create
    post "/feedback", FeedbackController, :create

    get "/loops", QueryController, :loops
    get "/runs", QueryController, :runs
    get "/cases", QueryController, :cases
    get "/handoffs", QueryController, :handoffs
    get "/topology", QueryController, :topology
  end
end
