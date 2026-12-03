class CreateSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :settings do |t|
      t.string :pairing_channel
      t.string :groups_channel
      t.string :mod_channel
      t.integer :pair_size, null: false, default: 2
      t.integer :group_size, null: false, default: 4
      t.text :pair_message, null: false
      t.text :group_message, null: false
      t.string :contact_name, null: false
      t.string :ignored_user_ids, array: true, null: false, default: []

      t.timestamps
    end
  end
end
