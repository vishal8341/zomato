class OrderCreationService
  def self.call(user_id:, items:, status: "placed")
    new(user_id: user_id, items: items, status: status).call
  end

  def initialize(user_id:, items:, status:)
    @user_id = user_id
    @items = normalize_items(items)
    @status = status.presence || "placed"
    @errors = []
  end

  def call
    validate_payload
    return failure if @errors.any?

    user = User.find_by(id: @user_id)
    return failure("User not found") if user.nil?

    order = nil
    ActiveRecord::Base.transaction do
      menu_items_by_id = load_menu_items_for_update
      raise ActiveRecord::Rollback if @errors.any?
      unless single_restaurant?(menu_items_by_id)
        @errors << "All menu items must belong to a single restaurant"
        raise ActiveRecord::Rollback
      end

      order = user.orders.create!(status: @status, total_price: 0, restaurant_id: menu_items_by_id.values.first.restaurant_id)
      total_price = build_order_items(order, menu_items_by_id)
      order.update!(total_price: total_price)
    end
    return failure if @errors.any?

    {
      success: true,
      data: Order.includes(order_items: :menu_item).find(order.id)
    }
  rescue ActiveRecord::RecordInvalid => e
    failure(e.record.errors.full_messages.to_sentence)
  rescue ActiveRecord::InvalidForeignKey
    failure("One or more menu items are no longer available")
  end

  private

  def normalize_items(items)
    grouped = {}

    Array(items).each do |item|
      normalized_item = item.respond_to?(:to_h) ? item.to_h.symbolize_keys : {}
      menu_item_id = normalized_item[:menu_item_id]
      quantity = normalized_item[:quantity].to_i
      key = menu_item_id.to_i
      grouped[key] ||= { menu_item_id: menu_item_id, quantity: 0 }
      grouped[key][:quantity] += quantity
    end

    grouped.values
  end

  def validate_payload
    return @errors << "Items must be provided" if @items.empty?

    @items.each_with_index do |item, idx|
      @errors << "Item #{idx + 1}: menu_item_id is required" if item[:menu_item_id].blank?
      @errors << "Item #{idx + 1}: quantity must be greater than 0" if item[:quantity].to_i <= 0
    end
  end

  def load_menu_items_for_update
    ids = @items.map { |item| item[:menu_item_id].to_i }.uniq
    menu_items = MenuItem.lock.where(id: ids).index_by(&:id)

    @items.each_with_index do |item, idx|
      menu_item = menu_items[item[:menu_item_id].to_i]
      if menu_item.nil?
        @errors << "Item #{idx + 1}: menu_item not found"
        next
      end
      next if menu_item.is_available?

      @errors << "Item #{idx + 1}: #{menu_item.name} is unavailable"
    end

    menu_items
  end

  def build_order_items(order, menu_items_by_id)
    total_price = 0.to_d

    @items.each do |item|
      menu_item = menu_items_by_id[item[:menu_item_id].to_i]
      quantity = item[:quantity].to_i
      line_price = menu_item.price
      total_price += line_price * quantity

      order.order_items.create!(
        menu_item: menu_item,
        quantity: quantity,
        price: line_price
      )
    end

    total_price
  end

  def single_restaurant?(menu_items_by_id)
    menu_items_by_id.values.map(&:restaurant_id).uniq.size == 1
  end

  def failure(message = nil)
    @errors << message if message.present?
    {
      success: false,
      errors: @errors.uniq
    }
  end
end
