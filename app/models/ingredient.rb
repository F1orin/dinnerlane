class Ingredient < ApplicationRecord
  has_many :recipes, through: :recipe_ingredients

  scope :autocomplete_names, ->(q) {
    where("name LIKE ? COLLATE NOCASE", "#{sanitize_sql_like(q)}%")
      .order(:name)
      .limit(10)
  }
end
