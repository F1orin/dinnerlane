class IngredientsController < ApplicationController
  SELECTED_SESSION_KEY = :selected_ingredients

  def index
    @ingredients = Ingredient.all
    @ingredient_names = @ingredients.pluck(:name)
    @selected_ingredients = read_selected_ingredients

    @query = params[:q].to_s.strip
    return if @query.blank?

    ingredient = Ingredient.find_by("name = ?", @query.downcase)
    if ingredient
      @selected_ingredients |= [ ingredient.name ]
    else
      flash[:notice] = "#{@query} not found"
    end

    write_selected_ingredients(@selected_ingredients)
    redirect_to ingredients_path
  end

  def remove
    ingredient_name = params[:name].to_s
    selected = read_selected_ingredients

    if ingredient_name.present? && selected.delete(ingredient_name)
    else
      flash[:notice] = "Ingredient was not selected"
    end

    write_selected_ingredients(selected)
    redirect_to ingredients_path
  end

  private

  def read_selected_ingredients
    Array(session[SELECTED_SESSION_KEY]).dup
  end

  def write_selected_ingredients(list)
    session[SELECTED_SESSION_KEY] = list
  end
end
