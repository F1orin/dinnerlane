class Ingredient < ApplicationRecord
  has_many :recipes, through: :recipe_ingredients

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  scope :autocomplete_names, ->(q) {
    where("name LIKE ? COLLATE NOCASE", "#{sanitize_sql_like(q)}%")
      .order(:name)
      .limit(10)
  }
end
