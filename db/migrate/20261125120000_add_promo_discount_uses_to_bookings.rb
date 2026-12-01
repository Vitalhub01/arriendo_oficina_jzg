# frozen_string_literal: true

class AddPromoDiscountUsesToBookings < ActiveRecord::Migration[8.0]
  def up
    add_column :bookings, :promo_discount_uses, :integer, default: 0, null: false

    execute <<~SQL.squish
      UPDATE bookings SET promo_discount_uses = 1 WHERE discount_code_id IS NOT NULL
    SQL
  end

  def down
    remove_column :bookings, :promo_discount_uses
  end
end