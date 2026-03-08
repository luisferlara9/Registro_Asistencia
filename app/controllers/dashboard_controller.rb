class DashboardController < ApplicationController
  def index
    @total_students = Student.count
    @total_teachers = 0 # No hay modelo de Teacher, se asume 0
    @total_courses = Course.count
    @today_attendance_present = Attendance.where(date: Date.today, status: 'present').count
    @today_attendance_absent = Attendance.where(date: Date.today, status: 'absent').count
    @weekly_attendance = calculate_weekly_attendance
    
    # Datos para formulario de registro rápido
    @courses = Course.all
    @selected_course = @courses.first
    
    # Registros recientes de asistencia
    @recent_attendances = Attendance.includes(:student, :course)
                                    .order(created_at: :desc)
                                    .limit(6)
    
    # Estadísticas del curso seleccionado (si existe)
    if @selected_course && Date.today.wday != 0
      @course_present = Attendance.where(
        course_id: @selected_course.id,
        date: Date.today,
        status: 'present'
      ).count
      @course_absent = Attendance.where(
        course_id: @selected_course.id,
        date: Date.today,
        status: 'absent'
      ).count
    else
      @course_present = 0
      @course_absent = 0
    end
    
    # Notificaciones importantes
    @notifications = generate_notifications
  end

  private

  def calculate_weekly_attendance
    days = {}
    7.downto(1) do |i|
      date = i.days.ago.to_date
      present = Attendance.where(date: date, status: 'present').count
      absent = Attendance.where(date: date, status: 'absent').count
      days[date.strftime('%a')] = { present: present, absent: absent }
    end
    days
  end

  def generate_notifications
    notifications = []
    
    # Notificación de ausencias frecuentes
    stubborn_absent_students = Attendance
      .where('date >= ?', 7.days.ago)
      .where(status: 'absent')
      .group(:student_id)
      .having('COUNT(*) >= 3')
      .select('student_id, COUNT(*) as count')
      .limit(2)
    
    stubborn_absent_students.each do |record|
      student = Student.find(record.student_id)
      notifications << {
        type: 'alert',
        icon: '!',
        title: "#{student.name} ha faltado #{record.count} veces",
        time: 'Hace poco',
        color: '#fee2e2'
      }
    end
    
    # Notificación de reporte disponible
    if @recent_attendances.any?
      notifications << {
        type: 'success',
        icon: '✓',
        title: 'Registros de asistencia actualizados',
        time: 'Hoy',
        color: '#dbeafe'
      }
    end
    
    # Notificación de cursos sin asistencia registrada
    courses_without_today = Course.where.not(
      id: Attendance.where(date: Date.today).select(:course_id)
    ).limit(1)
    
    if courses_without_today.any?
      course = courses_without_today.first
      notifications << {
        type: 'warning',
        icon: '⚠',
        title: "Asistencia pendiente: #{course.name}",
        time: 'Hoy',
        color: '#fef3c7'
      }
    end
    
    notifications
  end
end