class IngredientNormalizer
  UNITS = %w[cup cups teaspoon teaspoons tablespoon tablespoons can cans package packages slice slices packed pinch]
  PREP_WORDS = %w[mashed refrigerated shredded chopped cubed scalded fresh melted grated minced diced]
  DESCRIPTIVE_WORDS = %w[hot cold small large warm room-temperature]

  def self.normalize(raw_ingredient_str)
    normalized = raw_ingredient_str.to_s.downcase.strip

    # Remove simple number at the beginning
    normalized.gsub!(/\A\d+/, "")

    # Remove fractions at the beginning
    normalized.gsub!(/[½¼¾⅔⅓⅛⅝]/, "")

    # Remove units
    UNITS.each { |u| normalized.gsub!(/\b#{u}\b/, "") }

    # Remove preparation words
    PREP_WORDS.each { |w| normalized.gsub!(/\b#{w}\b/, "") }

    # Remove descriptive words
    DESCRIPTIVE_WORDS.each { |d| normalized.gsub!(/\b#{d}\b/, "") }

    # Remove brackets
    normalized.gsub!(/\([^)]*\)/, "")

    # Remove info after last comma
    normalized.gsub!(/,[^,]*$/, "")
    # puts "clean brackets: [#{normalized}]"

    normalized.strip
  end
end
