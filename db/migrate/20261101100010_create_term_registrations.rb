class CreateTermRegistrations < ActiveRecord::Migration[8.1]
  def change
    create_table :term_registrations do |t|
      t.references :exam_term, null: false, foreign_key: true
      t.references :student,   null: false, foreign_key: true
      t.references :grade,     null: true,  foreign_key: true
      t.string     :note,      default: ""
      t.datetime   :registered_at

      t.timestamps
    end

    add_index :term_registrations, [ :exam_term_id, :student_id ], unique: true
  end
end
