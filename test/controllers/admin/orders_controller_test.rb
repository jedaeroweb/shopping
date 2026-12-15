require "test_helper"

class Admin::OrdersControllerTest < ActionDispatch::IntegrationTest
  setup do
    users(:one).cart_items.create!(product: products(:shirt), quantity: 1)
    @order = Order.new(user: users(:one), recipient_name: "홍길동", phone: "010-1234-5678",
                       postal_code: "04524", address: "서울시 중구")
    assert @order.place_from_cart(expected_total: 19_900)
  end

  test "rejects non-admin users" do
    sign_in_as users(:one)
    patch admin_order_url(@order), params: { order: { status: "paid" } }

    assert_redirected_to root_url
    assert @order.reload.pending?
  end

  test "lists orders and changes status in order" do
    sign_in_as users(:admin)
    get admin_orders_url
    assert_select "tbody tr", 1
    get admin_order_url(@order)
    assert_response :success

    patch admin_order_url(@order), params: { order: { status: "delivered" } }
    assert @order.reload.pending?
    patch admin_order_url(@order), params: { order: { status: "paid" } }
    assert @order.reload.paid?
  end
end
