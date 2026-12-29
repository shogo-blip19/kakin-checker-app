class PresetTitle < ApplicationRecord
  belongs_to :user
  validates :game_title, presence: true, length: { maximum: 20 }
  normalizes :game_title, with: ->(t) { t.gsub(/\A[[:space:]]+|[[:space:]]+\z/, "") }

  has_many :pays
end
