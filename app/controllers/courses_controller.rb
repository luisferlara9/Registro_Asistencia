class CoursesController < ApplicationController
  before_action :set_course, only: %i[show edit update destroy enroll_students enroll unenroll]

  # GET /courses
  def index
    @courses = Course.all
  end

  # GET /courses/:id
  def show
  end

  # GET /courses/new
  def new
    @course = Course.new
  end

  # POST /courses
  def create
    @course = Course.new(course_params)
    if @course.save
      redirect_to @course, notice: "Curso creado exitosamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /courses/:id/edit
  def edit
  end

  # PATCH/PUT /courses/:id
  def update
    if @course.update(course_params)
      redirect_to @course, notice: "Curso actualizado exitosamente."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /courses/:id
  def destroy
    @course.destroy
    redirect_to courses_url, notice: "Curso eliminado exitosamente."
  end

  # GET /courses/:id/enroll_students
  def enroll_students
    @available_students = Student.where.not(id: @course.students.pluck(:id))
  end

  # POST /courses/:id/enroll
  def enroll
    student_ids = params[:student_ids] || []
    
    student_ids.each do |student_id|
      @course.enrollments.create(student_id: student_id) unless @course.enrollments.exists?(student_id: student_id)
    end
    
    redirect_to @course, notice: "#{student_ids.count} estudiante(s) inscrito(s) exitosamente."
  end

  # DELETE /courses/:id/unenroll/:student_id
  def unenroll
    student = Student.find(params[:student_id])
    enrollment = @course.enrollments.find_by(student: student)
    
    if enrollment&.destroy
      redirect_to @course, notice: "#{student.name} ha sido removido del curso."
    else
      redirect_to @course, alert: "No se pudo remover al estudiante del curso."
    end
  end

  private

  def set_course
    @course = Course.find(params[:id])
  end

  def course_params
    params.require(:course).permit(:name, :code)
  end
end
