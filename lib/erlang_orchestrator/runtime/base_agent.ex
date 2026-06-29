defmodule ErlangOrchestrator.Runtime.BaseAgent do
  @moduledoc false

  defmacro __using__(opts) do
    name_prefix = Keyword.fetch!(opts, :name_prefix)

    quote do
      use GenServer

      def start_link(opts) do
        id = Keyword.fetch!(opts, :id)
        GenServer.start_link(__MODULE__, %{id: id}, name: via(id))
      end

      def via(id),
        do: {:via, Registry, {ErlangOrchestrator.Runtime.Registry, {unquote(name_prefix), id}}}

      @impl true
      def init(state), do: {:ok, Map.merge(state, %{signals: [], decisions: []})}

      def ingest(id, signal), do: GenServer.call(via(id), {:ingest, signal})

      @impl true
      def handle_call({:ingest, signal}, _from, state) do
        decision = ErlangOrchestrator.Policies.RoutingPolicy.decide(signal)

        next = %{
          state
          | signals: [signal | state.signals],
            decisions: [decision | state.decisions]
        }

        {:reply, {:ok, decision}, next}
      end

      defoverridable init: 1, handle_call: 3
    end
  end
end
