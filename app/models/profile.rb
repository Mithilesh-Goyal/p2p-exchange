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

  def language_names
    languages.filter_map { |code| LANGUAGES[code] }
  end

  private

  # The checkbox group submits a blank entry; drop it and any repeats.
  def clean_languages
    self.languages = Array(languages).map(&:to_s).compact_blank.uniq
  end

  def languages_are_known
    unknown = languages - LANGUAGES.keys
    errors.add(:languages, "include an unknown language") if unknown.any?
  end

  def must_be_adult
    return if date_of_birth.blank?

    errors.add(:date_of_birth, "must make you at least #{MINIMUM_AGE} years old") if date_of_birth > MINIMUM_AGE.years.ago.to_date
  end
end
