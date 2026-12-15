class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      # 상품이 삭제돼도 주문 당시의 이름과 가격은 남긴다
      t.references :product, foreign_key: true
      t.string :product_name, null: false
      t.integer :price, null: false
      t.integer :quantity, null: false

      t.timestamps
    end
  end
end
