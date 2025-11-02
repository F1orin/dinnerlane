class RecipesController < ApplicationController
  SELECTED_SESSION_KEY = :selected_ingredients

  def index
    @query = params[:q].to_s.strip
    @selected_ingredients = read_selected_ingredients

    if @query.present?
      ingredient = Ingredient.find_by("LOWER(name) = ?", @query.downcase)
      if ingredient
        @selected_ingredients |= [ ingredient.name ]
        write_selected_ingredients(@selected_ingredients)
      else
        flash[:notice] = "#{@query} not found"
      end
    end

    ingredient_ids = Ingredient.where(name: @selected_ingredients).pluck(:id)

    if ingredient_ids.empty?
      load_random_recipes(5)
      @full_recipes = []
      @partial_recipes = []
      return
    end

    # Recipes that contain all selected ingredients
    full_recipes = Recipe.joins(:recipe_ingredients)
                      .where(recipe_ingredients: { ingredient_id: ingredient_ids })
                      .group("recipes.id")
                      .having("COUNT(DISTINCT recipe_ingredients.ingredient_id) = ?", ingredient_ids.size)
                      .includes(:ingredients)
    @full_pagy, @full_recipes = pagy(full_recipes, limit: 5)

    # Recipes that contain some (but not all) selected ingredients,
    # ordered by how many selected ingredients they contain (descending).
    @partial_recipes = Recipe.joins(:recipe_ingredients)
                    .where(recipe_ingredients: { ingredient_id: ingredient_ids })
                    .group("recipes.id")
                    .having("COUNT(DISTINCT recipe_ingredients.ingredient_id) < ?", ingredient_ids.size)
                    .select("recipes.*, COUNT(DISTINCT recipe_ingredients.ingredient_id) AS match_count")
                    .order("match_count DESC")
                    .includes(:ingredients)
                    .limit(5)
                    .to_a

    load_random_recipes(10) if @full_recipes.blank? && @partial_recipes.blank?
  end

  def remove_selected_ingredient
    name = params[:name].to_s
    selected = read_selected_ingredients

    if name.present? && selected.delete(name)
      flash[:notice] = "#{name} removed"
    else
      flash[:notice] = "Ingredient was not selected"
    end

    write_selected_ingredients(selected)
    redirect_to recipes_path
  end

  def ingredient_autocomplete
    query = params[:q].to_s.strip
    return head :ok if query.blank?

    render json: Ingredient.autocomplete_names(query).pluck(:name)
  end

  private

  def read_selected_ingredients
    Array(session[SELECTED_SESSION_KEY]).dup
  end

  def write_selected_ingredients(list)
    session[SELECTED_SESSION_KEY] = list
  end

  def load_random_recipes(limit = 5)
      base_scope = Recipe.includes(:ingredients).order(Arel.sql("RANDOM()"))
      @random_pagy, @random_recipes = pagy(base_scope, limit: limit)
  end
end
