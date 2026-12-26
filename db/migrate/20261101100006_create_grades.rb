class CreateGrades < ActiveRecord::Migration[8.1]
  def change
    create_table :grades do |t|
      t.string  :label,      null: false, limit: 20
      t.string  :grade_type, null: false, default: "Zp"
      t.boolean :passing,    null: false, default: true
      t.integer :sort_order, null: false, default: 0

      t.timestamps
    end

    add_index :grades, [ :label, :grade_type ], unique: true
    add_index :grades, :grade_type
  end
end
