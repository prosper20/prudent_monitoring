class CreateRiskAlerts < ActiveRecord::Migration[8.1]
  def change
    create_table :risk_alerts do |t|
      t.references :deal, null: false, foreign_key: true
      t.string :category, null: false
      t.string :title, null: false
      t.text :description
      t.integer :severity, null: false, default: 1
      t.integer :source, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.datetime :resolved_at
      t.timestamps
    end

    add_index :risk_alerts, %i[deal_id category status]
  end
end
