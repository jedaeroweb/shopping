require "test_helper"

class OrderTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @shirt = products(:shirt)
    @user.cart_items.create!(product: @shirt, quantity: 3)
  end

  test "places an order, takes stock and empties the cart" do
    order = build_order
    assert order.place_from_cart(expected_total: 59_700)

    assert_equal 59_700, order.reload.total_price
    assert_equal [ "티셔츠", 19_900, 3 ], order.order_items.sole.values_at(:product_name, :price, :quantity)
    assert_equal 7, @shirt.reload.stock
    assert_empty @user.cart_items.reload
  end

  test "is not placed when stock ran out, the price changed or the cart is empty" do
    @shirt.update!(stock: 2)
    assert_not_placed 59_700

    @shirt.update!(stock: 10, price: 20_000)
    assert_not_placed 59_700

    @user.cart_items.destroy_all
    assert_not_placed 0
  end

  test "requires valid shipping details" do
    order = build_order(phone: "abc", postal_code: "123", address: "")

    assert_not order.place_from_cart(expected_total: 59_700)
    assert_equal %i[address phone postal_code], order.errors.attribute_names.sort
  end

  test "canceling restores stock only once" do
    order = placed_order
    stale = Order.find(order.id)

    assert order.transition_to("canceled")
    assert_not stale.transition_to("canceled")
    assert_equal 10, @shirt.reload.stock
  end

  test "customers cannot cancel after payment" do
    order = placed_order
    order.transition_to("paid")

    assert_not order.cancel_by_customer
    assert order.reload.paid?
    assert_not order.transition_to("delivered")
  end

  test "keeps order history when the product and user are deleted" do
    order = placed_order
    Product.find(@shirt.id).destroy!
    User.find(@user.id).destroy!

    assert_nil order.reload.user
    assert_equal "티셔츠", order.order_items.sole.product_name
    assert order.transition_to("canceled")
  end

  private
    def build_order(**attributes)
      Order.new(user: @user, recipient_name: "홍길동", phone: "010-1234-5678",
                postal_code: "04524", address: "서울시 중구", **attributes)
    end

    def placed_order
      build_order.tap { |order| assert order.place_from_cart(expected_total: 59_700) }
    end

    def assert_not_placed(expected_total)
      stock = @shirt.reload.stock
      order = build_order

      assert_no_difference("Order.count") { assert_not order.place_from_cart(expected_total: expected_total) }
      assert order.errors[:base].any?
      assert_equal stock, @shirt.reload.stock
    end
end
