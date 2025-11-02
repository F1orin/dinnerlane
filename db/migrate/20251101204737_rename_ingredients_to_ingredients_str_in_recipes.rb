class RenameIngredientsToIngredientsStrInRecipes < ActiveRecord::Migration[8.1]
  def change
    rename_column :recipes, :ingredients, :ingredients_str
  end
end
