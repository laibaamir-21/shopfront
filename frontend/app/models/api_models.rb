# Lightweight presentation objects (NO ActiveRecord) wrapping Backend API JSON.
module ApiModels
  class Base
    attr_reader :raw

    def initialize(attrs = {})
      @raw = (attrs || {}).stringify_keys
    end

    def to_model
      self
    end

    def id
      @raw["id"]
    end

    def to_param
      id&.to_s
    end

    def persisted?
      id.present?
    end

    def new_record?
      !persisted?
    end

    def created_at
      val = @raw["created_at"]
      val.is_a?(String) ? Time.zone.parse(val) : val
    rescue StandardError
      nil
    end
  end

  class Category < Base
    attr_accessor :name, :products_count, :errors_list

    def initialize(attrs = {})
      super
      @name = @raw["name"]
      @products_count = @raw["products_count"].to_i
      @errors_list = []
    end

    def self.model_name
      ActiveModel::Name.new(self, nil, "Category")
    end

    def model_name
      self.class.model_name
    end

    def to_key
      persisted? ? [ id ] : nil
    end

    def errors
      @errors ||= ActiveModel::Errors.new(self)
    end
  end

  class Product < Base
    attr_accessor :name, :description, :price, :stock_quantity, :sku, :category_id, :category_name, :image_url, :sales_count

    def initialize(attrs = {})
      super
      @name = @raw["name"]
      @description = @raw["description"]
      @price = @raw["price"].to_f
      @stock_quantity = @raw["stock_quantity"].to_i
      @sku = @raw["sku"]
      @category_id = @raw["category_id"]
      @category_name = @raw["category_name"]
      @image_url = @raw["image_url"]
      @sales_count = @raw["sales_count"].to_i
    end

    def category
      return nil if category_id.blank? && category_name.blank?

      @category ||= Category.new("id" => category_id, "name" => category_name)
    end

    def name_was
      @name
    end

    def image?
      image_url.present?
    end

    def self.model_name
      ActiveModel::Name.new(self, nil, "Product")
    end

    def model_name
      self.class.model_name
    end

    def to_key
      persisted? ? [ id ] : nil
    end

    def errors
      @errors ||= ActiveModel::Errors.new(self)
    end
  end

  class User < Base
    attr_accessor :username, :email, :role

    def initialize(attrs = {})
      super
      @username = @raw["username"]
      @email = @raw["email"]
      @role = @raw["role"] || "customer"
    end

    def admin?
      role == "admin"
    end

    def customer?
      role == "customer"
    end

    def ==(other)
      other.is_a?(User) && id == other.id
    end

    def self.model_name
      ActiveModel::Name.new(self, nil, "User")
    end

    def model_name
      self.class.model_name
    end

    def to_key
      persisted? ? [ id ] : nil
    end

    def errors
      @errors ||= ActiveModel::Errors.new(self)
    end
  end

  class CartItem < Base
    attr_reader :product_id, :quantity, :subtotal, :product

    def initialize(attrs = {})
      super
      @product_id = @raw["product_id"]
      @quantity = @raw["quantity"].to_i
      @subtotal = @raw["subtotal"].to_f
      @product = Product.new(
        "id" => @raw["product_id"],
        "name" => @raw["product_name"],
        "price" => @raw["product_price"],
        "stock_quantity" => @raw["product_stock_quantity"],
        "image_url" => @raw["product_image_url"]
      )
    end

    def self.model_name
      ActiveModel::Name.new(self, nil, "CartItem")
    end

    def model_name
      self.class.model_name
    end

    def to_key
      persisted? ? [ id ] : nil
    end
  end

  class LineItem < Base
    attr_reader :product_id, :product_name, :quantity, :price, :subtotal

    def initialize(attrs = {})
      super
      @product_id = @raw["product_id"]
      @product_name = @raw["product_name"]
      @quantity = @raw["quantity"].to_i
      @price = @raw["price"].to_f
      @subtotal = @raw["subtotal"].to_f
    end

    def product
      @product ||= Product.new("id" => product_id, "name" => product_name, "price" => price)
    end
  end

  class Order < Base
    STATUSES = %w[paid shipped delivered cancelled].freeze

    attr_reader :user_id, :user_email, :status, :total_price, :line_items

    def initialize(attrs = {})
      super
      @user_id = @raw["user_id"]
      @user_email = @raw["user_email"]
      @status = @raw["status"] || "paid"
      @total_price = @raw["total_price"].to_f
      @line_items = Array(@raw["line_items"]).map { |li| LineItem.new(li) }
    end

    def user
      @user ||= User.new("id" => user_id, "email" => user_email)
    end

    def to_partial_path
      "orders/order"
    end
  end
end
