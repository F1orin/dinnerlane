require "test_helper"

class RecipeFilteringTest < ActionDispatch::IntegrationTest
  test "complete workflow: search, select, filter, remove" do
    ingredient = ingredients(:ingredient_one)

    # Visit homepage
    get recipes_path
    assert_response :success

    # Search for ingredient
    get recipes_path, params: { q: ingredient.name }
    assert_response :success
    assert_includes session[:selected_ingredients], ingredient.name

    # Verify filtering happens by checking rendered sections/messages
    full_header_present     = css_select("h4").any? { |h| h.text == "Perfect matches ✨" }
    partial_header_present  = css_select("h4").any? { |h| h.text == "Partial matches 🍳" }
    no_full_msg_present     = response.body.include?("No recipes match all your selected ingredients. Try removing some or browse the suggestions below.")
    assert full_header_present || partial_header_present || no_full_msg_present,
           "Expected full/partial recipes section or 'No recipes match...' message"

    # Remove ingredient
    delete selected_ingredient_recipes_path, params: { name: ingredient.name }
    assert_redirected_to recipes_path

    follow_redirect!
    assert_not_includes session[:selected_ingredients], ingredient.name
    assert_select ".badge", text: /#{Regexp.escape(ingredient.name)}/, count: 0
  end

  test "session persists selected ingredients across requests" do
    ingredient1 = ingredients(:ingredient_one)
    ingredient2 = ingredients(:ingredient_two)

    get recipes_path, params: { q: ingredient1.name }
    assert_includes session[:selected_ingredients], ingredient1.name

    get recipes_path, params: { q: ingredient2.name }
    assert_includes session[:selected_ingredients], ingredient1.name
    assert_includes session[:selected_ingredients], ingredient2.name
  end
end
