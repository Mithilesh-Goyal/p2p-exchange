class AddRecoveryCodesToUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :otp_recovery_digests, :text, array: true, default: [], null: false
    change_column :users, :last_otp_at, :bigint # epoch seconds; int4 overflows in 2038
  end

  def down
    remove_column :users, :otp_recovery_digests
    change_column :users, :last_otp_at, :integer
  end
end
