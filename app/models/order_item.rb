class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product, optional: true

  def subtotal
    price * quantity
  end
end
