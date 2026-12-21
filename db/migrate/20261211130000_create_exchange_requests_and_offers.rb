class CreateExchangeRequestsAndOffers < ActiveRecord::Migration[8.1]
  def change
    create_table :exchange_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :direction, null: false # 0 need_cash, 1 need_transfer
      t.integer :amount_inr, null: false # whole rupees
      t.string :city, null: false
      t.string :area
      t.text :note
      t.integer :status, null: false, default: 0
      t.datetime :expires_at, null: false
      t.timestamps
    end
    add_index :exchange_requests, %i[status direction]
    add_index :exchange_requests, "lower(city)", name: "index_exchange_requests_on_lower_city"
    add_check_constraint :exchange_requests, "amount_inr > 0", name: "exchange_requests_amount_positive"

    create_table :offers do |t|
      t.references :exchange_request, null: false, foreign_key: true
      t.references :responder, null: false, foreign_key: { to_table: :users }
      t.text :message
      t.integer :status, null: false, default: 0
      t.datetime :requester_done_at
      t.datetime :responder_done_at
      t.timestamps
    end
    add_index :offers, %i[exchange_request_id responder_id], unique: true
  end
end
