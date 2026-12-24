class CreateCommodityPrices < ActiveRecord::Migration[8.1]
  def change
    create_table :commodity_prices do |t|
      t.string :commodity, null: false
      t.string :name
      t.decimal :price, precision: 15, scale: 4, null: false
      t.string :currency, null: false, default: "USD"
      t.string :unit
      t.string :source, null: false
      t.boolean :simulated, null: false, default: false
      t.decimal :change_24h_percent, precision: 8, scale: 4
      t.datetime :fetched_at, null: false
      t.timestamps
    end

    add_index :commodity_prices, %i[commodity fetched_at]
  end
end
