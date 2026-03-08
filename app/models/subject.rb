class Subject < ApplicationRecord
  validates :name, presence: true

  belongs_to :course
  has_many :schedules
end