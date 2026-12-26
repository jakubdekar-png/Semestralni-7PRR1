class CreateSubjects < ActiveRecord::Migration[8.1]
  def change
    create_table :subjects do |t|
      t.string  :code,            null: false, limit: 10
      t.string  :name,            null: false, limit: 50
      t.integer :credits,         null: false, default: 5
      t.integer :lecture_hours,   null: false, default: 2
      t.integer :seminar_hours,   null: false, default: 2
      t.string  :completion_type, null: false, default: "Zp"
      t.text    :annotation,      null: false

      t.timestamps
    end

    add_index :subjects, :code, unique: true
    add_index :subjects, :completion_type
  end
end
