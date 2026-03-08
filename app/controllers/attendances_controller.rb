class AttendancesController < ApplicationController
  before_action :set_attendance, only: %i[show edit update destroy]

  # GET /attendances
  def index
    @courses = Course.all
    @attendances = Attendance.all
  end

  # GET /attendances/:id
  def show
  end

  # GET /attendances/new
  def new
    @attendance = Attendance.new
  end

  # GET /attendances/students/:course_id (AJAX endpoint)
  def students
    @course = Course.find(params[:course_id])
    render json: @course.students.map { |s| { id: s.id, name: s.name } }
  end

  # POST /attendances
  def create
    course_id = params[:attendance][:course_id]
    date = params[:attendance][:date]
    status = params[:attendance][:status]
    student_ids = params[:attendance][:student_ids] || []
    
    if student_ids.empty?
      redirect_to new_attendance_path, alert: "Debes seleccionar al menos un estudiante."
      return
    end
    
    created_count = 0
    student_ids.each do |student_id|
      attendance = Attendance.new(
        course_id: course_id,
        student_id: student_id,
        date: date,
        status: status
      )
      created_count += 1 if attendance.save
    end
    
    if created_count > 0
      redirect_to attendances_path, notice: "#{created_count} asistencia(s) registrada(s) exitosamente."
    else
      redirect_to new_attendance_path, alert: "Error al registrar las asistencias."
    end
  end

  # GET /attendances/:id/edit
  def edit
  end

  # PATCH/PUT /attendances/:id
  def update
    if @attendance.update(attendance_params)
      redirect_to attendances_path, notice: "Asistencia actualizada exitosamente."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /attendances/:id
  def destroy
    @attendance.destroy
    redirect_to attendances_path, notice: "Asistencia eliminada exitosamente."
  end

  private

  def set_attendance
    @attendance = Attendance.find(params[:id])
  end

  def attendance_params
    params.require(:attendance).permit(:student_id, :course_id, :date, :status)
  end
end
