class Profile < ApplicationRecord
  MINIMUM_AGE = 18

  audited
  belongs_to :user

  validates :full_name, length: { maximum: 100 }
  validates :city, length: { maximum: 80 }
  validates :preferred_language, inclusion: { in: %w[en hi] }, allow_blank: true
  validate :must_be_adult

  def complete?
    full_name.present? && city.present? && date_of_birth.present?
  end

  private

  def must_be_adult
    return if date_of_birth.blank?

    errors.add(:date_of_birth, "must make you at least #{MINIMUM_AGE} years old") if date_of_birth > MINIMUM_AGE.years.ago.to_date
  end
end
