class ReportsController < ApplicationController
  def index
    @courses = Course.all
    @students = Student.all
  end

  def course_report
    @course = Course.find(params[:course_id])
    @attendances = @course.attendances.includes(:student).order(date: :desc)
    
    # Estadísticas del curso
    @total_students = @course.students.count
    @total_sessions = @attendances.select(:date).distinct.count
    @present_count = @attendances.where(status: 'present').count
    @absent_count = @attendances.where(status: 'absent').count
    @late_count = @attendances.where(status: 'late').count
    @justified_count = @attendances.where(status: 'justified').count
  end

  def student_report
    @student = Student.find(params[:student_id])
    @attendances = @student.attendances.includes(:course).order(date: :desc)
    
    # Estadísticas del estudiante
    @total_courses = @student.courses.count
    @total_sessions = @attendances.count
    @present_count = @attendances.where(status: 'present').count
    @absent_count = @attendances.where(status: 'absent').count
    @late_count = @attendances.where(status: 'late').count
    @justified_count = @attendances.where(status: 'justified').count
    
    # Calcular porcentaje de asistencia
    if @total_sessions > 0
      @attendance_percentage = ((@present_count.to_f + @justified_count.to_f) / @total_sessions * 100).round(1)
    else
      @attendance_percentage = 0
    end
  end
end