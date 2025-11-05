require "test_helper"

class RecipeIngredientTest < ActiveSupport::TestCase
  test "fixture is valid" do
    recipe_ingredient = recipe_ingredients(:one)
    assert recipe_ingredient.valid?
  end

  test "requires recipe" do
    recipe_ingredient = RecipeIngredient.new(ingredient: ingredients(:ingredient_one))

    assert_not recipe_ingredient.valid?
    assert_includes recipe_ingredient.errors[:recipe], "must exist"
  end

  test "requires ingredient" do
    recipe_ingredient = RecipeIngredient.new(recipe: recipes(:recipe_one))

    assert_not recipe_ingredient.valid?
    assert_includes recipe_ingredient.errors[:ingredient], "must exist"
  end

  test "links recipe and ingredient from fixtures" do
    recipe_ingredient = recipe_ingredients(:one)

    assert_equal recipes(:recipe_one), recipe_ingredient.recipe
    assert_equal ingredients(:ingredient_one), recipe_ingredient.ingredient
  end
end
