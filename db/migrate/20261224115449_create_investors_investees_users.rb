class CreateInvestorsInvesteesUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :investors do |t|
      t.string :name, null: false
      t.string :contact_email
      t.timestamps
    end

    create_table :investees do |t|
      t.string :name, null: false
      t.string :contact_email
      t.timestamps
    end

    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.integer :role, null: false, default: 0
      t.references :investor, foreign_key: true
      t.references :investee, foreign_key: true
      t.timestamps
    end

    add_index :users, :email, unique: true
  end
end
