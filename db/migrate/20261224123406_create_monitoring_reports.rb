class CreateMonitoringReports < ActiveRecord::Migration[8.1]
  def change
    create_table :monitoring_reports do |t|
      t.references :deal, null: false, foreign_key: true
      t.string :title, null: false
      t.text :observations
      t.text :findings
      t.integer :status, null: false, default: 0
      t.decimal :reported_actual_volume, precision: 15, scale: 2
      t.datetime :published_at
      t.string :verified_by
      t.timestamps
    end
  end
end
