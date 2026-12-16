# frozen_string_literal: true

class CreateBookmarks < ActiveRecord::Migration[8.1]
  def change
    create_table :bookmarks do |t|
      t.string :title, null: false
      t.string :url, null: false, limit: 2048
      t.text :description
      t.references :folder, foreign_key: true
      t.boolean :favorite, null: false, default: false
      t.boolean :archived, null: false, default: false
      t.timestamps
    end

    add_index :bookmarks, :created_at
    add_index :bookmarks, :favorite
    add_index :bookmarks, :archived
  end
end
