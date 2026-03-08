class Enrollment < ApplicationRecord
  belongs_to :course
  belongs_to :student

  validates :student_id, uniqueness: { scope: :course_id, message: "ya está inscrito en este curso" }
  validates :course_id, presence: true
  validates :student_id, presence: true
end