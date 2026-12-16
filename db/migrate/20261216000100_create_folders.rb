# frozen_string_literal: true

class CreateFolders < ActiveRecord::Migration[8.1]
  def change
    create_table :folders do |t|
      t.string :name, null: false
      t.timestamps
    end

    add_index :folders, 'LOWER(name)', unique: true, name: 'index_folders_on_lower_name'
  end
end
