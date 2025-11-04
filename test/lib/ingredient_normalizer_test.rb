require "test_helper"

class IngredientNormalizerTest < ActiveSupport::TestCase
  # Quantity cleanup
  test "removes simple quantity for singular ingredient" do
    assert_equal "egg", IngredientNormalizer.normalize("1 egg")
  end
  test "removes fraction quantity without singularization" do
    assert_equal "something", IngredientNormalizer.normalize("½ something")
  end
  test "removes simple + fraction quantity without singularization" do
    assert_equal "something", IngredientNormalizer.normalize("1 ½ something")
  end
  test "works when there's no quantity" do
    assert_equal "something", IngredientNormalizer.normalize("something")
  end

  # Units cleanup
  test "removes cup" do
    assert_equal "milk", IngredientNormalizer.normalize("cup milk")
  end
  test "removes cups" do
    assert_equal "milk", IngredientNormalizer.normalize("cups milk")
  end

  # Additional info after last comma cleanup
  test "removes info after last comma" do
    assert_equal "sugar", IngredientNormalizer.normalize("sugar, or more as needed")
  end
  test "removes info after only last comma" do
    assert_equal "salt", IngredientNormalizer.normalize("salt, pepper, something else")
  end

  # Brackets cleanup
  test "removes brackets at the beginning" do
    assert_equal "milk", IngredientNormalizer.normalize(" (something) milk")
  end
  test "removes brackets in the middle" do
    assert_equal "milk", IngredientNormalizer.normalize("cup (something qwe) milk")
  end
  test "removes brackets at the end" do
    assert_equal "milk", IngredientNormalizer.normalize("cups milk (.1 something)")
  end

  # Complex real cases
  test "complex real case 1" do
    assert_equal "biscuit dough", IngredientNormalizer.normalize("3 (12 ounce) packages refrigerated biscuit dough")
  end
  test "complex real case 2" do
    assert_equal "bananas", IngredientNormalizer.normalize("2 ⅓ cups mashed overripe bananas")
  end

  test "complex real case 3" do
    assert_equal "apple", IngredientNormalizer.normalize("1 apple - peeled, cored, and chopped")
  end

  # Additional transformations
  test "drops descriptors and temperature info" do
    assert_equal "milk", IngredientNormalizer.normalize("2 ¾ cups warm milk (110 degrees F/45 degrees C)")
  end

  test "keeps only the first core ingredient when joined by and" do
    assert_equal "salt", IngredientNormalizer.normalize("salt and freshly ground black pepper")
  end

  test "removes preparation descriptors and trailing form words" do
    assert_equal "basil", IngredientNormalizer.normalize("fresh basil leaves")
  end

  test "strips adjectives down to the core protein" do
    assert_equal "chicken", IngredientNormalizer.normalize("2 boneless skinless chicken breasts")
  end
end
