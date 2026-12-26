class CreateRooms < ActiveRecord::Migration[8.1]
  def change
    create_table :rooms do |t|
      t.string  :code,        null: false, limit: 5
      t.string  :description, null: false, limit: 30
      t.integer :capacity,    null: false
      t.string  :building

      t.timestamps
    end

    add_index :rooms, :code, unique: true
  end
end
