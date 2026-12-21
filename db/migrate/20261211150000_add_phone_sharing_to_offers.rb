class AddPhoneSharingToOffers < ActiveRecord::Migration[8.1]
  def change
    add_column :offers, :requester_phone_shared_at, :datetime
    add_column :offers, :responder_phone_shared_at, :datetime
  end
end
