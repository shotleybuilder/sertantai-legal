defmodule SertantaiLegal.Scraper.ChangeVocabulary.Evidence.Resolved do
  @moduledoc "A change's chosen attributes, and the source each came from."
  @enforce_keys [
    :operation,
    :level,
    :territory,
    :date,
    :by,
    :retained,
    :partial,
    :saved,
    :sources
  ]
  defstruct [
    :operation,
    :level,
    :territory,
    :date,
    :by,
    :retained,
    :partial,
    :saved,
    :sources,
    commenced_by: nil,
    stages: nil,
    tiers: %{},
    conflicts: []
  ]

  @type t :: %__MODULE__{
          operation: atom() | nil,
          level: :provision | :words,
          territory: String.t() | nil,
          date: Date.t() | nil,
          by: String.t() | nil,
          commenced_by: String.t() | nil,
          stages: [map()] | nil,
          retained: boolean(),
          partial: boolean(),
          saved: boolean(),
          sources: %{atom() => atom() | nil},
          tiers: %{atom() => :primary | :derived | nil},
          conflicts: [{atom(), term(), term()}]
        }
end
