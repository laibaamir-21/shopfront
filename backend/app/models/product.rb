class Product < ApplicationRecord
  belongs_to :category, optional: true
  has_many :cart_items, dependent: :destroy
  has_many :line_items, dependent: :destroy

  validates :name, presence: true, length: { minimum: 3 }
  validates :sku, presence: true, uniqueness: true
  validates :price, numericality: { greater_than: 0 }
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0, only_integer: true }

  scope :search, ->(query) {
    if query.present?
      pattern = "%#{sanitize_sql_like(query)}%"
      where("name ILIKE :q OR description ILIKE :q", q: pattern)
    end
  }

  scope :in_category, ->(category_id) {
    where(category_id: category_id) if category_id.present?
  }

  def sold_count
    line_items.sum(:quantity)
  end

  def as_api_json(include_sales: false)
    data = {
      id: id,
      name: name,
      description: description,
      price: price.to_f,
      stock_quantity: stock_quantity,
      sku: sku,
      category_id: category_id,
      category_name: category&.name,
      image_url: image_url,
      created_at: created_at,
      updated_at: updated_at
    }
    data[:sales_count] = sold_count if include_sales
    data
  end
end
