# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
require "json"

# Path to your JSON file
path = Rails.root.join("db", "seed_data", "recipes-en.json")

# Parse the JSON file
recipes = JSON.parse(File.read(path))

ActiveRecord::Base.transaction do
  recipes.each_with_index do |r, idx|
    recipe = Recipe.create!(
      title: r["title"],
      ingredients_str: (r["ingredients"] || []).join("; "),
      cook_time: r["cook_time"],
      prep_time: r["prep_time"],
      ratings: r["ratings"],
      category: r["category"]
    )

    puts "Parsing recipe #{idx + 1}: #{r["title"]}"
    (r["ingredients"] || []).each do |ing|
      normalized_ing = IngredientNormalizer.normalize(ing)
      if normalized_ing.blank?
        puts "  Skipping blank ingredient: '#{ing}'"
        next
      end

      ingredient = Ingredient.find_or_create_by!(name: normalized_ing)
      RecipeIngredient.find_or_create_by!(recipe:, ingredient:)
    end
  end
end

puts "Seeded #{recipes.size} recipes"
