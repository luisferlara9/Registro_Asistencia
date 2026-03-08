class RemoveScheduleIdFromAttendances < ActiveRecord::Migration[7.2]
  def change
    remove_column :attendances, :schedule_id, :integer
  end
end
