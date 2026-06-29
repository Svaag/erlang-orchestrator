defmodule ErlangOrchestrator.Resources.BaseResource do
  @moduledoc false

  defmacro __using__(opts) do
    table = Keyword.fetch!(opts, :table)

    quote do
      use Ash.Resource,
        domain: ErlangOrchestrator.Resources,
        data_layer: AshPostgres.DataLayer

      postgres do
        table unquote(table)
        repo(ErlangOrchestrator.Repo)
      end

      actions do
        defaults [:read, :destroy, create: :*, update: :*]
      end

      attributes do
        uuid_primary_key :id
        attribute :payload, :map, default: %{}, public?: true
        create_timestamp :inserted_at
        update_timestamp :updated_at
      end
    end
  end
end
