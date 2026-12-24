class CreateDealsRepaymentsMilestones < ActiveRecord::Migration[8.1]
  def change
    create_table :deals do |t|
      t.references :investor, null: false, foreign_key: true
      t.references :investee, null: false, foreign_key: true
      t.string :reference, null: false
      t.string :commodity, null: false
      t.string :commercial_activity
      t.string :unit, null: false, default: "metric tonnes"
      t.decimal :capital_deployed, precision: 15, scale: 2, null: false, default: 0
      t.decimal :expected_procurement_volume, precision: 15, scale: 2
      t.decimal :actual_procurement_volume, precision: 15, scale: 2
      t.decimal :deviation_threshold, precision: 5, scale: 2, null: false, default: 10
      t.decimal :procurement_price, precision: 15, scale: 2
      t.decimal :projected_selling_price, precision: 15, scale: 2
      t.integer :status, null: false, default: 0
      t.date :started_on
      t.date :expected_completion_on
      t.timestamps
    end

    add_index :deals, :reference, unique: true

    create_table :repayments do |t|
      t.references :deal, null: false, foreign_key: true
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.date :recorded_on, null: false
      t.string :note
      t.timestamps
    end

    create_table :milestones do |t|
      t.references :deal, null: false, foreign_key: true
      t.string :name, null: false
      t.date :target_date
      t.integer :status, null: false, default: 0
      t.timestamps
    end
  end
end
