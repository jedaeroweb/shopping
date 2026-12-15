class CartItem < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validate :product_must_be_orderable, if: -> { product && quantity }

  def orderable?
    product.orderable?(quantity)
  end

  def subtotal
    product.price * quantity
  end

  private
    def product_must_be_orderable
      errors.add(:base, :not_orderable, stock: product.stock) unless orderable?
    end
end
