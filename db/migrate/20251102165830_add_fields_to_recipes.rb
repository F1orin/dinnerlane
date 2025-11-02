class AddFieldsToRecipes < ActiveRecord::Migration[8.1]
  def change
    add_column :recipes, :cook_time, :integer
    add_column :recipes, :prep_time, :integer
    add_column :recipes, :ratings, :decimal, precision: 3, scale: 2
    add_column :recipes, :category, :string
  end
end
