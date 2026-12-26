class CreateExamTerms < ActiveRecord::Migration[8.1]
  def change
    create_table :exam_terms do |t|
      t.references :room,    null: false, foreign_key: true
      t.references :teacher, null: false, foreign_key: true
      t.references :subject, null: false, foreign_key: true
      t.datetime   :starts_at,             null: false
      t.datetime   :registration_deadline
      t.integer    :max_students,          null: false
      t.string     :note,                  null: false, default: "", limit: 255

      t.timestamps
    end

    add_index :exam_terms, :starts_at
    add_index :exam_terms, [ :subject_id, :starts_at ]
  end
end
