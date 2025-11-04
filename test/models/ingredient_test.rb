require "test_helper"

class IngredientTest < ActiveSupport::TestCase
  test "should have valid factory" do
    ingredient = ingredients(:ingredient_one)
    assert ingredient.valid?
  end

  test "should require name" do
    ingredient = Ingredient.new
    assert_not ingredient.valid?
    assert_includes ingredient.errors[:name], "can't be blank"
  end

  test "should have unique name" do
    existing = ingredients(:ingredient_one)
    duplicate = Ingredient.new(name: existing.name)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "autocomplete_names should return matching ingredients" do
    ingredient = ingredients(:ingredient_one)
    results = Ingredient.autocomplete_names(ingredient.name[0..1])
    assert_includes results.pluck(:name), ingredient.name
  end

  test "autocomplete_names should be case insensitive" do
    ingredient = ingredients(:ingredient_one)
    results = Ingredient.autocomplete_names(ingredient.name.upcase[0..1])
    assert results.count > 0
  end

  test "autocomplete_names should limit results to 10" do
    15.times { |i| Ingredient.create!(name: "apple#{i}") }
    results = Ingredient.autocomplete_names("apple")
    assert_equal 10, results.count
  end
end
