# frozen_string_literal: true

class CreateWerknetzProTables < ActiveRecord::Migration[7.0]
  def change
    create_table :werknetz_pro_entries do |t|
      t.integer :user_id, null: false
      t.string :key, null: false, limit: 120
      t.text :value, null: false
      t.timestamps
    end
    add_index :werknetz_pro_entries, %i[user_id key], unique: true

    create_table :werknetz_pro_vertragsanfragen do |t|
      t.string :art, null: false
      t.integer :user_id
      t.string :name, null: false
      t.string :email, null: false
      t.string :vertrag
      t.string :zeitpunkt
      t.text :nachricht
      t.string :ip_address
      t.timestamps
    end
    add_index :werknetz_pro_vertragsanfragen, :created_at
  end
end
