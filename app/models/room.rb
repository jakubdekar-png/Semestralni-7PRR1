# == Schema Information
#
# Table name: rooms
#
#  id          :integer          not null, primary key
#  building    :string
#  capacity    :integer          not null
#  code        :string(5)        not null
#  description :string(30)       not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
# Indexes
#
#  index_rooms_on_code  (code) UNIQUE
#
class Room < ApplicationRecord
  has_many :exam_terms, dependent: :restrict_with_error

  before_validation :normalize_code

  validates :code,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { in: 2..5 },
            format: { with: /\A[A-Z]{1,2}\d{2,3}\z/, message: :invalid_room_code }
  validates :description, presence: true, length: { in: 3..30 }
  validates :capacity,
            presence: true,
            numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 500 }

  scope :ordered, -> { order(:code) }
  scope :large, ->(min_capacity = 30) { where("capacity >= ?", min_capacity).order(capacity: :desc) }

  def display_label
    "#{code} – #{description} (kap. #{capacity})"
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[code description capacity building created_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[exam_terms]
  end

  private

  def normalize_code
    self.code = code.to_s.strip.upcase if code.present? # sjednoceni kodu mistnosti na velka pismena
  end
end
