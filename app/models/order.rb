class Order < ApplicationRecord
  TRANSITIONS = {
    "pending" => %w[paid canceled],
    "paid" => %w[shipped canceled],
    "shipped" => %w[delivered],
    "delivered" => [],
    "canceled" => []
  }.freeze

  belongs_to :user, optional: true
  has_many :order_items, dependent: :destroy

  enum :status, TRANSITIONS.keys.index_by(&:itself), default: "pending"

  validates :recipient_name, presence: true, length: { maximum: 50 }
  validates :address, presence: true, length: { maximum: 200 }
  validates :phone, format: { with: /\A[\d\-+ ]{8,20}\z/ }
  validates :postal_code, format: { with: /\A\d{5}\z/ }

  # 장바구니를 주문으로 바꾸고 재고를 차감한다.
  # expected_total은 고객이 화면에서 확인한 금액으로, 그 사이 금액이 바뀌었으면 주문하지 않는다.
  def place_from_cart(expected_total:)
    return false unless valid?

    user.with_lock do
      cart_items = user.cart_items.order(:product_id).to_a
      cart_items.each { |item| item.product.lock! }
      self.total_price = cart_items.sum(&:subtotal)

      check_cart(cart_items, expected_total)
      next false if errors.any?

      cart_items.each do |item|
        order_items.build(product: item.product, product_name: item.product.name,
                          price: item.product.price, quantity: item.quantity)
        item.product.decrement!(:stock, item.quantity)
      end
      save!
      cart_items.each(&:destroy!)
      true
    end
  end

  def next_statuses
    TRANSITIONS.fetch(status)
  end

  def transition_to(new_status)
    with_lock do
      next false unless next_statuses.include?(new_status)

      restore_stock if new_status == "canceled"
      update!(status: new_status)
    end
  end

  # 고객은 결제 전 주문만 직접 취소할 수 있다
  def cancel_by_customer
    with_lock { pending? && transition_to("canceled") }
  end

  private
    def check_cart(cart_items, expected_total)
      errors.add(:base, :empty_cart) if cart_items.empty?
      cart_items.reject(&:orderable?).each do |item|
        errors.add(:base, :not_orderable, name: item.product.name)
      end
      if errors.empty? && total_price != expected_total
        errors.add(:base, :total_changed)
      end
    end

    def restore_stock
      order_items.includes(:product).order(:product_id).each do |item|
        item.product&.increment!(:stock, item.quantity)
      end
    end
end
