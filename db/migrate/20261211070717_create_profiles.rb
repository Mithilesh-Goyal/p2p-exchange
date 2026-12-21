class CreateProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :profiles do |t|
      t.references :user, null: false, foreign_key: true
      t.string :full_name
      t.string :city
      t.string :preferred_language
      t.date :date_of_birth

      t.timestamps
    end
  end
end
