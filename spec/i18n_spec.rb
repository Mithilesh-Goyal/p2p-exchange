require "rails_helper"

# The app is fully available in English and Hindi, so both files must define the same keys
# and use the same %{placeholders}.
RSpec.describe "Translations" do
  def flatten(hash, prefix = nil)
    hash.flat_map do |key, value|
      path = [ prefix, key ].compact.join(".")
      value.is_a?(Hash) ? flatten(value, path).to_a : [ [ path, value ] ]
    end.to_h
  end

  let(:english) { flatten(YAML.load_file(Rails.root.join("config/locales/en.yml"))["en"]) }
  let(:hindi) { flatten(YAML.load_file(Rails.root.join("config/locales/hi.yml"))["hi"]) }

  it "defines every English key in Hindi" do
    expect(english.keys - hindi.keys).to be_empty
  end

  it "has no Hindi key without an English one" do
    hindi_only = hindi.keys - english.keys
    # Devise strings that only exist for Hindi on top of the gem's own translations.
    expect(hindi_only - [ "devise.failure.account_suspended" ]).to be_empty
  end

  it "uses the same placeholders in both languages" do
    placeholders = ->(text) { text.to_s.scan(/%\{(\w+)\}/).flatten.sort }
    mismatched = english.keys.select { |key| hindi.key?(key) && placeholders.call(english[key]) != placeholders.call(hindi[key]) }
    expect(mismatched).to be_empty
  end
end
