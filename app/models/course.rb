class Course < ApplicationRecord
  validates :name, presence: true
  validates :code, presence: true, uniqueness: true

  has_many :subjects
  has_many :enrollments
  has_many :students, through: :enrollments
  has_many :attendances
end