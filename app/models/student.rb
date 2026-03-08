class Student < ApplicationRecord
  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :student_id, presence: true, uniqueness: true

  has_many :attendances
  has_many :enrollments
  has_many :courses, through: :enrollments
end