class RecipesController < ApplicationController
  def index
    @selected_ingredients = session[:selected_ingredients] || []
    ingredient_ids = Ingredient.where(name: @selected_ingredients).pluck(:id)

    if ingredient_ids.empty?
      base_scope = Recipe.includes(:ingredients).order(Arel.sql("RANDOM()"))
      @pagy, @random_recipes = pagy(base_scope, limit: 5)
      return
    end

    # Recipes that contain all selected ingredients
    full_match = Recipe.joins(:recipe_ingredients)
                      .where(recipe_ingredients: { ingredient_id: ingredient_ids })
                      .group("recipes.id")
                      .having("COUNT(DISTINCT recipe_ingredients.ingredient_id) = ?", ingredient_ids.size)
                      .includes(:ingredients)
                      .limit(5)
                      .to_a

    # Recipes that contain some (but not all) selected ingredients,
    # ordered by how many selected ingredients they contain (descending).
    partial_match = Recipe.joins(:recipe_ingredients)
                    .where(recipe_ingredients: { ingredient_id: ingredient_ids })
                    .group("recipes.id")
                    .having("COUNT(DISTINCT recipe_ingredients.ingredient_id) < ?", ingredient_ids.size)
                    .select("recipes.*, COUNT(DISTINCT recipe_ingredients.ingredient_id) AS match_count")
                    .order("match_count DESC")
                    .includes(:ingredients)
                    .limit(5)
                    .to_a

    @full_recipes = full_match
    @partial_recipes = partial_match

    load_random_recipes(3) if @full_recipes.blank? && @partial_recipes.blank?
  end

  private

  def load_random_recipes(limit = 5)
    ids = Recipe.pluck(:id).sample(limit)
    Recipe.where(id: ids).includes(:ingredients)
  end
end
