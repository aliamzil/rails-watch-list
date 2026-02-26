class Movie < ApplicationRecord
  has_many :bookmarks
  # Un film ne peut pas être supprimé s'il a des signets (on ne met PAS dependent: :destroy ici)
  validates :title, presence: true, uniqueness: true
  validates :overview, presence: true
end
