require "test_helper"

class RecipeTest < ActiveSupport::TestCase
  test "should have valid factory" do
    recipe = recipes(:recipe_one)
    assert recipe.valid?
  end

  test "should require title" do
    recipe = Recipe.new
    assert_not recipe.valid?
    assert_includes recipe.errors[:title], "can't be blank"
  end

  test "should have many ingredients through recipe_ingredients" do
    recipe = recipes(:recipe_one)
    assert_respond_to recipe, :ingredients
    assert_respond_to recipe, :recipe_ingredients
  end

  test "should count distinct ingredients correctly" do
    recipe = recipes(:recipe_one)
    ingredient_count = recipe.recipe_ingredients.count
    assert_equal ingredient_count, recipe.ingredients.count
  end

  test "should destroy associated recipe_ingredients when destroyed" do
    recipe = recipes(:recipe_one)
    ingredient_count = recipe.recipe_ingredients.count
    assert ingredient_count > 0

    recipe.destroy
    assert_equal 0, RecipeIngredient.where(recipe_id: recipe.id).count
  end

  test "should validate numericality of cook_time, prep_time, and ratings" do
    recipe = Recipe.new(title: "Test Recipe", cook_time: -5, prep_time: "abc", ratings: 6)

    assert_not recipe.valid?
    assert_includes recipe.errors[:cook_time], "must be greater than or equal to 0"
    assert_includes recipe.errors[:prep_time], "is not a number"
    assert_includes recipe.errors[:ratings], "must be less than or equal to 5"
  end

  test "should allow nil values for cook_time, prep_time, and ratings" do
    recipe = Recipe.new(title: "Test Recipe", cook_time: nil, prep_time: nil, ratings: nil)
    assert recipe.valid?
  end
end
