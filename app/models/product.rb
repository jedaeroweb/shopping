class Product < ApplicationRecord
  IMAGE_TYPES = %w[image/png image/jpeg image/webp].freeze
  MAX_IMAGE_SIZE = 5.megabytes

  belongs_to :product_category
  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :nullify

  has_one_attached :image do |attachable|
    attachable.variant :card, resize_to_fill: [ 400, 400 ]
    attachable.variant :large, resize_to_limit: [ 800, 800 ]
  end

  attribute :remove_image, :boolean, default: false

  validates :name, presence: true
  # 원(KRW) 단위 정수
  validates :price, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  validate :image_must_be_acceptable

  before_save :detach_image, if: :remove_image

  scope :active, -> { where(active: true) }

  def sold_out?
    stock.zero?
  end

  def orderable?(quantity)
    active? && quantity <= stock
  end

  private
    def image_must_be_acceptable
      return unless attachment_changes["image"] && image.attached?

      errors.add(:image, "은 PNG, JPG, WEBP 파일만 올릴 수 있습니다") unless image.content_type.in?(IMAGE_TYPES)
      errors.add(:image, "은 5MB 이하여야 합니다") if image.byte_size > MAX_IMAGE_SIZE
    end

    # 새 이미지를 함께 올렸다면 교체가 우선한다
    def detach_image
      self.image = nil unless attachment_changes["image"]
    end
end
