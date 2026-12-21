class ReplacePreferredLanguageWithLanguagesOnProfiles < ActiveRecord::Migration[8.1]
  def up
    add_column :profiles, :languages, :string, array: true, default: [], null: false
    execute <<~SQL.squish
      UPDATE profiles SET languages = ARRAY[preferred_language]
      WHERE preferred_language IN ('en', 'hi')
    SQL
    remove_column :profiles, :preferred_language
  end

  def down
    add_column :profiles, :preferred_language, :string
    execute "UPDATE profiles SET preferred_language = languages[1] WHERE languages[1] IN ('en', 'hi')"
    remove_column :profiles, :languages
  end
end
