class Attendance < ApplicationRecord
  validates :date, presence: true
  validates :status, presence: true

  belongs_to :student
  belongs_to :course
end