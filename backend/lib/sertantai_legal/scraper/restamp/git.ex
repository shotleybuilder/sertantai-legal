defmodule SertantaiLegal.Scraper.Restamp.Git do
  @moduledoc """
  The backend's files at a git revision, for `mix lat.restamp`: a reader
  of one file, the files there, and the revisions touching some paths.
  Read-only git plumbing; paths are backend-relative, the repository the
  backend's own unless given.
  """

  @doc "A reader of backend files at `rev` (nil for a file not there)."
  @spec reader(String.t(), String.t()) :: (String.t() -> String.t() | nil)
  def reader(rev, root \\ repo()) do
    fn file ->
      case git(root, ["show", "#{rev}:backend/#{file}"]) do
        {out, 0} -> out
        _ -> nil
      end
    end
  end

  @doc "A reader of backend files as they are on disk now."
  @spec disk() :: (String.t() -> String.t() | nil)
  def disk do
    fn file ->
      case File.read(SertantaiLegal.Scraper.SourceVersion.path(file)) do
        {:ok, c} -> c
        _ -> nil
      end
    end
  end

  @doc "Every backend file at `rev`, sorted."
  @spec files(String.t(), String.t()) :: [String.t()]
  def files(rev, root \\ repo()) do
    {out, 0} = git(root, ["ls-tree", "-r", "--name-only", rev, "--", "backend/"])

    out
    |> String.split("\n", trim: true)
    |> Enum.map(&String.replace_prefix(&1, "backend/", ""))
  end

  @doc "The commits touching any of `paths` (backend-relative) since `since`, oldest first."
  @spec revisions([String.t()], String.t(), String.t()) :: [String.t()]
  def revisions(paths, since, root \\ repo()) do
    {out, 0} =
      git(
        root,
        ["log", "--reverse", "--format=%H", "--since=#{since}", "--"] ++
          Enum.map(paths, &"backend/#{&1}")
      )

    String.split(out, "\n", trim: true)
  end

  defp git(root, args), do: System.cmd("git", args, cd: root, stderr_to_stdout: true)

  @doc "The repository holding the backend."
  @spec repo() :: String.t()
  def repo, do: Path.expand("..", SertantaiLegal.Scraper.SourceVersion.path(""))
end
