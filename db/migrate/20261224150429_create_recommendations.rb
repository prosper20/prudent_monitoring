class CreateRecommendations < ActiveRecord::Migration[8.1]
  def change
    create_table :recommendations do |t|
      t.references :deal, null: false, foreign_key: true
      t.references :risk_alert, foreign_key: true
      t.text :body, null: false
      t.string :created_by
      t.timestamps
    end
  end
end
