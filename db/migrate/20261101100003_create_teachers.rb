class CreateTeachers < ActiveRecord::Migration[8.1]
  def change
    create_table :teachers do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string :teacher_code, null: false, limit: 20
      t.string :first_name,   null: false, limit: 30
      t.string :last_name,    null: false, limit: 30
      t.string :title_before, limit: 20, default: ""
      t.string :title_after,  limit: 20, default: ""
      t.string :department

      t.timestamps
    end

    add_index :teachers, :teacher_code, unique: true
    add_index :teachers, :last_name
  end
end
