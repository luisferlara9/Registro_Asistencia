class Schedule < ApplicationRecord
  validates :day_of_week, presence: true
  validates :start_time, presence: true
  validates :end_time, presence: true

  belongs_to :subject
  belongs_to :teacher
  has_many :attendances
end