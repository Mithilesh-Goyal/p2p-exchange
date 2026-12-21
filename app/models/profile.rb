class Profile < ApplicationRecord
  MINIMUM_AGE = 18
  LANGUAGES = {
    "en" => "English", "hi" => "Hindi", "mr" => "Marathi", "gu" => "Gujarati", "bn" => "Bengali", "ta" => "Tamil",
    "te" => "Telugu", "kn" => "Kannada", "ml" => "Malayalam", "pa" => "Punjabi", "ur" => "Urdu", "other" => "Other"
  }.freeze

  audited
  belongs_to :user

  validates :full_name, length: { maximum: 100 }
  validates :city, length: { maximum: 80 }
  validate :languages_are_known
  before_validation :clean_languages
  validate :must_be_adult

  def complete?
    full_name.present? && city.present? && date_of_birth.present?
  end

  def self.language_name(code)
    I18n.t("languages.#{code}", default: LANGUAGES[code])
  end

  def language_names
    languages.select { |code| LANGUAGES.key?(code) }.map { |code| self.class.language_name(code) }
  end

  private

  # The checkbox group submits a blank entry; drop it and any repeats.
  def clean_languages
    self.languages = Array(languages).map(&:to_s).compact_blank.uniq
  end

  def languages_are_known
    unknown = languages - LANGUAGES.keys
    errors.add(:languages, :unknown) if unknown.any?
  end

  def must_be_adult
    return if date_of_birth.blank?

    errors.add(:date_of_birth, :too_young, age: MINIMUM_AGE) if date_of_birth > MINIMUM_AGE.years.ago.to_date
  end
end
