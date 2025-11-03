# frozen_string_literal: true

class IngredientNormalizer
  UNITS = %w[
    bag bags ball balls bar bars bottle bottles box boxes bunch bunches can cans clove cloves
    container containers cube cubes cup cups dash drop drops each envelope envelopes fillet fillets
    fluid ounces gallon gallons head heads jar jars link links loaf loaves ounce ounces
    packet packets package packages packed piece pieces pinch pinches pint pints pound pounds
    quart quarts scoop scoops sheet sheets slice slices splash sprig sprigs square squares
    stalk stalks stick sticks strip strips tablespoon tablespoons tablespoonful teaspoon teaspoons
    tub tubs wedge wedges
  ].freeze
  PREP_WORDS = %w[
    baked beaten blanched boil-in-bag boiling broken chopped cooked cracked crumbled crushed cubed
    cut diagonally diced finely firmly fresh freshly grated ground halved mashed matchstick-cut melted
    minced peeled pitted pre-cooked pre-made pre-washed prepared processed raw refrigerated scalded
    shaved shredded sifted skinless sliced soft squeezed steamed thickly thinly toasted torn trimmed
    unbaked uncooked unfiltered unpeeled unsalted unseasoned unsweetened washed
  ].freeze
  DESCRIPTIVE_WORDS = %w[
    aged assorted best-quality bite-size bite-sized bottled boxed british cold firm firmly
    homemade hot large leftover medium mild miniature petite plain pure room-temperature small
    thick thin very warm
  ].freeze

  WORDS_UNION = Regexp.union(UNITS + PREP_WORDS + DESCRIPTIVE_WORDS)

  SPACE_RE = /\s+/.freeze

  COMBINED_RE = /
    \A\d+\s+\d+\/\d+               |   # leading mixed fraction
    \A\d+\/\d+                     |   # leading fraction
    \A\d++                         |   # leading integer
    \A\.\d++                       |   # leading decimal like .666
    \A\d+%                         |   # leading percentage like 1%
    [½¼¾⅔⅓⅛⅝⅜⅞]++                  |   # fraction chars
    \b(?:#{WORDS_UNION.source})\b  |   # any word from the lists
    \([^)]*+\)                     |   # parentheticals
    ,[^,]*+\z                         # after the last comma, strict EoS
  /xu.freeze

  def self.normalize(raw_ingredient_str)
    s = raw_ingredient_str.to_s.strip.downcase
    return "" if s.empty?

    s.gsub!(COMBINED_RE, " ")

    s.gsub!(SPACE_RE, " ")
    s.strip!
    s
  end
end
