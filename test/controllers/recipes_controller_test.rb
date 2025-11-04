require "test_helper"

class RecipesControllerTest < ActionDispatch::IntegrationTest
  test "should get index without ingredients" do
    get recipes_path
    assert_response :success
    assert_select "h4", text: "Recipes for inspiration"
    assert_select ".card-title", minimum: 1
  end

  test "should find ingredient and add to selected" do
    ingredient = ingredients(:ingredient_one)
    get recipes_path, params: { q: ingredient.name }
    assert_response :success

    # Session updated
    assert_includes session[:selected_ingredients], ingredient.name
    # Badge rendered
    assert_select ".badge", text: /#{Regexp.escape(ingredient.name)}/
  end

  test "should show notice for non-existent ingredient" do
    get recipes_path, params: { q: "nonexistent_ingredient" }
    assert_response :success
    assert_equal "nonexistent_ingredient not found", flash[:notice]
  end

  test "should show recipes sections when filtering by two ingredients" do
    ingredient1 = ingredients(:ingredient_one)
    ingredient2 = ingredients(:ingredient_two)

    get recipes_path, params: { q: ingredient1.name }
    get recipes_path, params: { q: ingredient2.name }
    assert_response :success

    assert_includes session[:selected_ingredients], ingredient1.name
    assert_includes session[:selected_ingredients], ingredient2.name

    assert_select ".badge", text: /#{Regexp.escape(ingredient1.name)}/
    assert_select ".badge", text: /#{Regexp.escape(ingredient2.name)}/

    # At least one of the result sections should be present
    full_header_present = css_select("h4").any? { |h| h.text == "Recipes with all selected ingredients" }
    partial_header_present = css_select("h4").any? { |h| h.text == "Recipes with some of the selected ingredients" }
    assert full_header_present || partial_header_present, "Expected full or partial recipes section to be present"
  end

  test "should remove selected ingredient" do
    ingredient = ingredients(:ingredient_one)

    get recipes_path, params: { q: ingredient.name }
    assert_includes session[:selected_ingredients], ingredient.name

    delete selected_ingredient_recipes_path, params: { name: ingredient.name }
    assert_redirected_to recipes_path

    follow_redirect!
    assert_not_includes session[:selected_ingredients], ingredient.name
    assert_select ".badge", text: /#{Regexp.escape(ingredient.name)}/, count: 0
  end

  test "should handle empty ingredient list gracefully" do
    RecipeIngredient.delete_all
    Ingredient.delete_all
    get recipes_path
    assert_response :success
  end
  test "paginates full recipes without assigns" do
    common = Ingredient.find_or_create_by!(name: "common_ingredient")

    21.times do |i|
      recipe = Recipe.create!(title: "Common #{i}")
      RecipeIngredient.create!(recipe: recipe, ingredient: common)
    end

    get recipes_path, params: { q: common.name }
    assert_response :success

    assert_select "h4", text: "Recipes with all selected ingredients"
    assert_select 'nav.pagy-bootstrap.nav[aria-label="Pages"]'
  end
end
