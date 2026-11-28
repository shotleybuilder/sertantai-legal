defmodule SertantaiLegal.Scraper.Amendment.Reader.ModifyingSchedule do
  @moduledoc """
  Whether a provision lies in a Schedule of modifications: one the provision
  giving it effect (its Reference, "Regulation 2(b)") says the amended law
  "shall have effect subject to the modifications specified in that
  Schedule". Its "for … there shall be substituted …" changes no text (RULES
  rule 9: a modification is not a text change). SI 1974/1885 Sch.2 on the
  Explosives Act 1875 had read as 42 substitutions and insertions (Settle,
  2026-11-28). Pure.
  """

  import SweetXml

  alias SertantaiLegal.Scraper.AmendingLaw.{Doc, Text}

  @subject_to ~r/\b(?:have|has|having)\s+effect\s+subject\s+to\s+the\s+(?:following\s+)?modifications?\b/iu
  @reference ~r/^\s*(Section|Regulation|Article|Rule)\s+(\d+[A-Z]*)((?:\s*\([0-9A-Za-z]+\))*)/u

  @doc "True when `id` lies in a Schedule its Reference's provision makes modifications."
  @spec within?(Doc.t(), String.t()) :: boolean()
  def within?(doc, id) do
    with [_, n] <- Regex.run(~r/^schedule-([^-]+)/, id),
         ref when ref != nil <- reference_id(doc, "schedule-#{n}"),
         words when is_binary(words) <- Text.words_of(doc, ref) do
      words =~ @subject_to
    else
      _ -> false
    end
  end

  # "Regulation 2(b)" → regulation-2-b
  defp reference_id(doc, schedule) do
    with el when el != nil <- Doc.element(doc, schedule),
         [_, kind, n, brackets] <-
           Regex.run(@reference, el |> xpath(~x"./Reference//text()"ls) |> Enum.join()) do
      parts = Regex.scan(~r/\(([0-9A-Za-z]+)\)/, brackets, capture: :all_but_first)
      Enum.join([String.downcase(kind), n | List.flatten(parts)], "-")
    else
      _ -> nil
    end
  end
end
