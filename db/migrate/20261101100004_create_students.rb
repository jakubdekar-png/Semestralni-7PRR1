class CreateStudents < ActiveRecord::Migration[8.1]
  def change
    create_table :students do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string  :student_code,  null: false, limit: 10
      t.string  :first_name,    null: false, limit: 30
      t.string  :last_name,     null: false, limit: 30
      t.string  :study_program
      t.integer :study_year,    null: false, default: 1
      t.boolean :gdpr_consent,  null: false, default: false

      t.timestamps
    end

    add_index :students, :student_code, unique: true
    add_index :students, :last_name
  end
end
