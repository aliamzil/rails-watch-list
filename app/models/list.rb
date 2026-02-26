class List < ApplicationRecord
  # Quand on supprime une liste, on supprime ses bookmarks
  has_many :bookmarks, dependent: :destroy
  has_many :movies, through: :bookmarks
  validates :name, presence: true, uniqueness: true
end
