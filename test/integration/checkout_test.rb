require "test_helper"

class CheckoutTest < ActionDispatch::IntegrationTest
  test "returns to the product after signing in" do
    get product_url(products(:shirt))
    post session_url, params: { email_address: users(:one).email_address, password: "password123" }

    assert_redirected_to product_url(products(:shirt))
  end

  test "cart and orders require sign in" do
    [ cart_url, orders_url, new_order_url ].each do |url|
      get url
      assert_redirected_to new_session_url
    end
  end

  test "adding to cart while signed out does not return to a POST-only url" do
    add_to_cart products(:shirt), 1
    assert_redirected_to new_session_url

    post session_url, params: { email_address: users(:one).email_address, password: "password123" }
    assert_redirected_to root_url
  end

  test "adds to cart, orders and cancels" do
    sign_in_as users(:one)
    2.times { add_to_cart products(:shirt), 1 }
    follow_redirect!
    assert_select ".total", /39,800/

    item = users(:one).cart_items.sole
    patch cart_item_url(item), params: { cart_item: { quantity: 3 } }
    assert_equal 3, item.reload.quantity

    get new_order_url
    assert_select "input[name=expected_total][value='59700']"

    post orders_url, params: { expected_total: 59_700, order: shipping.merge(phone: "x") }
    assert_response :unprocessable_content

    post orders_url, params: { expected_total: 59_700, order: shipping }
    order = users(:one).orders.sole
    assert_redirected_to order_url(order)
    follow_redirect!
    assert_response :success
    get orders_url
    assert_select "td", "티셔츠"

    patch cancel_order_url(order)
    assert order.reload.canceled?
    assert_equal 10, products(:shirt).reload.stock
  end

  test "rejects sold out and inactive products" do
    sign_in_as users(:one)

    add_to_cart products(:keyboard), 1
    assert_redirected_to product_url(products(:keyboard))
    add_to_cart products(:hidden), 1
    assert_response :not_found
    assert_equal 0, CartItem.count
  end

  test "cannot touch another user's cart or order" do
    item = users(:admin).cart_items.create!(product: products(:shirt), quantity: 1)
    order = Order.new(user: users(:admin), **shipping)
    sign_in_as users(:one)

    delete cart_item_url(item)
    assert_response :not_found

    assert order.place_from_cart(expected_total: 19_900)
    get order_url(order)
    assert_response :not_found
    patch cancel_order_url(order)
    assert_response :not_found
  end

  private
    def add_to_cart(product, quantity)
      post cart_items_url, params: { cart_item: { product_id: product.id, quantity: quantity } }
    end

    def shipping
      { recipient_name: "홍길동", phone: "010-1234-5678", postal_code: "04524", address: "서울시 중구" }
    end
end
