# frozen_string_literal: true

class IngredientNormalizer
  UNITS = %w[cup cups teaspoon teaspoons tablespoon tablespoons can cans package packages slice slices packed pinch].freeze
  PREP_WORDS = %w[mashed refrigerated shredded chopped cubed scalded fresh melted grated minced diced].freeze
  DESCRIPTIVE_WORDS = %w[hot cold small large warm room-temperature].freeze

  WORDS_UNION = Regexp.union(UNITS + PREP_WORDS + DESCRIPTIVE_WORDS)

  SPACE_RE = /\s+/.freeze

  COMBINED_RE = /
    \A\d++                         |   # leading integer (possessive)
    [½¼¾⅔⅓⅛⅝]++                    |   # fraction chars (possessive)
    \b(?:#{WORDS_UNION.source})\b  |   # any word from the lists
    \([^)]*+\)                     |   # parentheticals (possessive)
    ,[^,]*+\z                         # after the last comma, strict EoS
  /xui.freeze
  # flags: x=extended (comments), u=unicode, i=case-insensitive

  def self.normalize(raw_ingredient_str)
    s = raw_ingredient_str.to_s.strip
    return "" if s.empty?

    # Single pass remove/replace with a space
    s.gsub!(COMBINED_RE, " ")

    # Collapse whitespace once and trim
    s.gsub!(SPACE_RE, " ")
    s.strip!
    s
  end
end
