defmodule PublicProjects.NihonKojinBango do
  @moduledoc ~S"""
  Validates the Individual Number (My Number) of Japan (個人番号 / マイナンバー (Kojin Bangō / My Number)).

  Twelve digits, issued to every resident of Japan since 2016. The twelfth digit is a check digit:
  the first eleven digits are each multiplied by a position-dependent weight (6,5,4,3,2 for
  positions 1-5; 7,6,5,4,3,2 for positions 6-11), summed, taken Modulus-11, and the remainder
  subtracted from 11 (remainders of 0 or 1 both yield a check digit of 0). Unifies tax,
  social-security, and health-insurance administration under one number.

  Twelve digits, the last a check of the first eleven weighted 2 to 7 then 2 to 6 from the right:
  11 minus the sum modulo 11, or 0 when the remainder is 0 or 1.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.NihonKojinBango.validate("1234 5678 9018")
      :ok
      iex> PublicProjects.NihonKojinBango.validate("§234 5678 9018")
      {:error, :characters}
      iex> PublicProjects.NihonKojinBango.compact("1234 5678 9018")
      "123456789018"

  This module is the Elixir twin of the Rust crate `nihon-kojin-bango`: same rules, same error
  kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Individual Number (My Number) (Japan) that has passed `validate/1`, held in its compact form.
  Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal structs.
  """
  @type t :: %__MODULE__{value: String.t()}

  @typedoc """
  Why an identifier failed validation: which rule it broke. The kinds are the same in every
  identifier package of this family, and match the Rust crates' `Error` variants:

  * `:characters`: Characters that cannot appear in this identifier. For this identifier: a
    character outside the identifier's alphabet, such as a letter where only digits belong, a
    lower-case letter, or a symbol.
  * `:length`: The wrong number of characters. For this identifier: too few or too many characters
    once separators are removed.
  * `:checksum`: The check digit or check letter does not match. For this identifier: the check
    digit or check letter does not match the rest of the number, which usually means a typing
    mistake.
  * `:date`: An embedded date of birth that is not a real calendar date. Never reported by this
    identifier; it exists so that every identifier package has the same error kinds.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). Never reported by this identifier; it exists so that every identifier
    package has the same error kinds.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.NihonKojinBango.parse!/1` when a value fails validation. The `:kind`
    field is the rule broken; the message is `PublicProjects.NihonKojinBango.describe(kind)` and
    never contains any part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.NihonKojinBango.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.NihonKojinBango.describe(kind)
  end

  @doc ~S"""
  Validates a Individual Number (My Number) (Japan). The value is first reduced to its compact
  form; the rules then run in order and the first one broken is returned as `{:error, kind}`.
  Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.NihonKojinBango.validate("1234 5678 9018")
      :ok
      iex> PublicProjects.NihonKojinBango.validate("§234 5678 9018")
      {:error, :characters}
  """
  @spec validate(String.t()) :: :ok | {:error, kind()}
  def validate(value) when is_binary(value) do
    # Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(compact_unchecked(value))
  end

  @doc ~S"""
  Returns `true` when `validate/1` accepts the identifier.

  ## Examples

      iex> PublicProjects.NihonKojinBango.valid?("1234 5678 9018")
      true
      iex> PublicProjects.NihonKojinBango.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier with its separators (space, dot,
  dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
  decides whether a value is acceptable. Applying it twice gives the same result as applying it
  once.

  ## Examples

      iex> PublicProjects.NihonKojinBango.compact("1234 5678 9018")
      "123456789018"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.NihonKojinBango.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.NihonKojinBango` struct.

  ## Examples

      iex> PublicProjects.NihonKojinBango.parse("1234 5678 9018")
      {:ok, %PublicProjects.NihonKojinBango{value: "123456789018"}}
      iex> PublicProjects.NihonKojinBango.parse("§234 5678 9018")
      {:error, :characters}
  """
  @spec parse(String.t()) :: {:ok, t()} | {:error, kind()}
  def parse(value) when is_binary(value) do
    case validate(value) do
      :ok -> {:ok, %__MODULE__{value: compact_unchecked(value)}}
      {:error, kind} -> {:error, kind}
    end
  end

  @doc ~S"""
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.NihonKojinBango.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.NihonKojinBango.parse!("1234 5678 9018"))
      "123456789018"
      iex> PublicProjects.NihonKojinBango.parse!("§234 5678 9018")
      ** (PublicProjects.NihonKojinBango.Error) characters that cannot appear in this identifier
  """
  @spec parse!(String.t()) :: t()
  def parse!(value) when is_binary(value) do
    case parse(value) do
      {:ok, id} -> id
      {:error, kind} -> raise Error, kind: kind
    end
  end

  defimpl String.Chars do
    def to_string(%{value: value}), do: value
  end

  # -------------------------------------------------------------------------------------------
  # The validator. It receives the compact form and applies the scheme's rules in order,
  # returning the first rule broken as {:error, kind}, or :ok when every rule passes. It
  # returns exactly what the Rust crate's validator returns for the same input.

  defp validate_compact(s) do
    # An Individual Number (My Number) is twelve digits.
    with :ok <- check_digits(s, [12]) do
      # The first eleven digits, read from the right (the digit next to the check first), are
      # weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
      sum =
        binary_part(s, 0, 11)
        |> digits_of()
        |> Enum.reverse()
        |> weighted_sum([2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])

      remainder = rem(sum, 11)
      # Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
      check = if remainder <= 1, do: 0, else: 11 - remainder
      # The twelfth digit must equal the computed check, else Checksum.
      if check == number(binary_part(s, 11, 1)), do: :ok, else: {:error, :checksum}
    end
  end

  # Removes separators; see compact/1.
  defp compact_unchecked(value) do
    strip_separators(value)
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

  # The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
  # The separators are ASCII, so working on bytes leaves every multi-byte character intact.
  defp strip_separators(value) do
    for <<b <- value>>, b not in [?\s, ?., ?-, ?/], into: "", do: <<b>>
  end

  # True when `s` is non-empty and every byte is an ASCII digit.
  defp is_digits(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9))
  end

  # Every byte a digit (else :characters), and one of the allowed lengths (else :length).
  defp check_digits(s, lengths) do
    cond do
      not is_digits(s) -> {:error, :characters}
      byte_size(s) not in lengths -> {:error, :length}
      true -> :ok
    end
  end

  # The value of each byte of an all-digit string, as a list.
  defp digits_of(s) do
    for <<b <- s>>, do: rem(b + 208, 256)
  end

  # The decimal value of an all-digit string; long input saturates at 2^64 - 1, as Rust's u64.
  defp number(s) do
    for <<b <- s>>, reduce: 0 do
      n -> min(n * 10 + rem(b + 208, 256), 18_446_744_073_709_551_615)
    end
  end

  # The sum of each digit times its weight, over as many digits as there are weights.
  defp weighted_sum(digits, weights) do
    digits |> Enum.zip(weights) |> Enum.map(fn {d, w} -> d * w end) |> Enum.sum()
  end
end
