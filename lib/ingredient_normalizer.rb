# frozen_string_literal: true

require "set"

class IngredientNormalizer
  FRACTION_MAP = {
    "¼"=>"1/4", "½"=>"1/2", "¾"=>"3/4", "⅐"=>"1/7", "⅑"=>"1/9", "⅒"=>"1/10", "⅓"=>"1/3", "⅔"=>"2/3",
    "⅕"=>"1/5", "⅖"=>"2/5", "⅗"=>"3/5", "⅘"=>"4/5", "⅙"=>"1/6", "⅚"=>"5/6", "⅛"=>"1/8", "⅜"=>"3/8",
    "⅝"=>"5/8", "⅞"=>"7/8"
  }.freeze
  FRACTION_REGEX = Regexp.union(FRACTION_MAP.keys).freeze

  QUANTITY_WORDS = Set.new(%w[
    a an any couple few one two three four five six seven eight nine ten eleven twelve dozen half
    quarter third fourth fifth sixth seventh eighth ninth tenth several
  ]).freeze

  UNIT_WORDS = Set.new(%w[
    bag bags bar bars block blocks bottle bottles box boxes bundle bundles bunch bunches can cans
    carton cartons clamshell clamshells clove cloves container containers cup cups cupful cupfuls
    dash dashes drop drops ear ears fillet fillets filet filets g gallon gallons gram grams handful
    handfuls head heads jar jars kilogram kilograms kg lb lbs liter liters l loaf loaves milligram
    milligrams mg milliliter milliliters ml nugget nuggets ounce ounces oz packet packets package
    packages pat pats piece pieces pint pints pod pods pound pounds quart quarts roll rolls sachet
    sachets scoop scoops sheet sheets slice slices spear spears sprig sprigs stalk stalks stick
    sticks strip strips tablespoon tablespoons tbsp tbsps teaspoon teaspoons tsp tsps tub tubs wedge
    wedges pinch pinches spoonful spoonfuls
  ]).freeze

  DESCRIPTOR_WORDS = Set.new(%w[
    about active aged all almost approx approximately aromatic around additional baked blanched boned
    bone boneless browned brown candied caramelized charred chilled chopped coarse coarsely cold cool
    cracked creamy crisp crispy crushed cubed diced divided drained dried dry extra extra-virgin
    fat-free fatfree fine finely firm firmly fresh freshly frozen generous golden grated ground halved
    hard hearty heaping heaped hot instant jarred julienned juiced juicy large larger lean light lightly
    little loose loosely lukewarm mashed medium melted minced mini miniature natural needed optional
    original over overripe packed parboiled peeled plain plus powdered prepared pressed pureed quick
    quick-cooking raw reduced reduced-fat reducedfat reserved ripe roughly rough salted seasoned seedless
    separated shredded sifted skin skinless sliced smoked soft softened split stirred thawed thick thin
    toasted trimmed unsalted unsweetened warm warmed warmer wet whole zested additional desired extra
    virgin more taste needed black blue green red pink purple orange yellow white silver golden baked
    broiled fried grilled roasted simmered steamed sauteed seared stir-fried stirfried toasted braised
    chopped crushed diced minced sliced julienned grated mashed smashed peeled seeded deveined destemmed
    stemmed trimmed cored pitted cleaned rinsed drained battered buttered creamed crumbed cut cracked
    rolled granulated confectioners caster icing powdered sweetened unsweetened sweet savory spicy smoky
    tangy tart mild bold rich smooth crunchy tender tenderized room temperature degrees degree f c cooled
    cool cold chilled reheated refrigerated warmed rapid instant fast quick quick-rise quickrise extra virgin
    low lowfat low-fat low-sodium lowsodium sodium reduced reducedsodium lite lightened drained rinsed dried
    coarsely finely roughly firmly loosely lightly beaten whipped whisked stirred combined blended mixed
    folded glazed basted brined marinated pickled smoked active dry cooking
  ]).freeze

  STOP_WORDS = Set.new(%w[
    a an and any as at be by from of per some that the these this those your my our their its
  ]).freeze

  BOUNDARY_WORDS = Set.new(%w[
    for to into in on onto over from about around between among alongside beside besides toward towards
    against during after before until upon versus vs with without
  ]).freeze

  TRAILING_NOISE_WORDS = Set.new(
    UNIT_WORDS.to_a + %w[
      chunk chunks cube cubes ring rings quarter quarters half halves third thirds leaf leaves floret florets
      pod pods segment segments section sections link links breast breasts thigh thighs leg legs drumstick
      drumsticks tender tenders rib ribs loin loins shoulder shoulders butt butts tip tips end ends steak
      steaks chop chops roast roasts wedge wedges piece pieces strip strips spear spears sprig sprigs stalk
      stalks bunch bunches head heads ear ears clove cloves
    ]).freeze

  # Precompute unions to reduce includes? checks
  IGNORABLE_WORDS = (QUANTITY_WORDS | UNIT_WORDS | STOP_WORDS | DESCRIPTOR_WORDS).freeze

  CONNECTOR_PATTERN = /\b(?:and|or|plus|with)\b.*$/.freeze
  CONNECTOR_CUT = Regexp.union(
    /\s&\s.*$/,            # “ & ...”
    %r{\s/\s.*$},          # “ / ...”
    CONNECTOR_PATTERN
  ).freeze

  PARENTHETICALS = /\([^)]*\)|\[[^\]]*\]|\{[^}]*\}/.freeze
  ANNOTATION_CUT = /(?:\s[-–—]\s.*|[;:,].*)/.freeze

  TOKEN_REGEX = /[a-z0-9]+/.freeze
  NUMERIC_REGEX = /\A\d+(?:\.\d+)?\z/.freeze

  class << self
    def normalize(raw_ingredient_str)
      ingredient = raw_ingredient_str.to_s.downcase
      ingredient = normalize_unicode_fractions(ingredient)
      ingredient = ingredient.gsub(PARENTHETICALS, " ")
      ingredient = ingredient.sub(ANNOTATION_CUT, "")
      ingredient = ingredient.sub(CONNECTOR_CUT, "").strip
      tokens     = tokenize(ingredient)
      core       = extract_core_tokens(tokens)
      core.join(" ").strip
    end

    private

    def normalize_unicode_fractions(str)
      str.gsub(FRACTION_REGEX) { " #{FRACTION_MAP[$&]} " }
    end

    def tokenize(str)
      # Pull contiguous [a-z0-9] sequences; faster than multiple gsubs/split/cleanup
      str.scan(TOKEN_REGEX)
    end

    def extract_core_tokens(tokens)
      core = []
      tokens.each do |t|
        # Skip numbers and ignorable words
        next if numeric_token?(t) || IGNORABLE_WORDS.include?(t)

        # Boundaries only matter after we’ve seen some core
        if BOUNDARY_WORDS.include?(t)
          break unless core.empty?
          next
        end

        core << t
      end

      core.pop while core.last && TRAILING_NOISE_WORDS.include?(core.last)
      core
    end

    def numeric_token?(token)
      NUMERIC_REGEX.match?(token)
    end
  end
end
