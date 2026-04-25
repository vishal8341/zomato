module Api
  module V1
    class OrdersController < ActionController::API
      def create
        result = OrderCreationService.call(
          user_id: order_params[:user_id],
          status: order_params[:status],
          items: order_params[:items]
        )

        if result[:success]
          render json: serialize_order(result[:data]), status: :created
        else
          render json: { errors: result[:errors] }, status: :unprocessable_content
        end
      end

      private

      def order_params
        params.permit(:user_id, :status, items: [:menu_item_id, :quantity])
      end

      def serialize_order(order)
        {
          id: order.id,
          user_id: order.user_id,
          restaurant_id: order.restaurant_id,
          status: order.status,
          total_price: order.total_price.to_s,
          items: order.order_items.map do |item|
            {
              menu_item_id: item.menu_item_id,
              quantity: item.quantity,
              price: item.price.to_s
            }
          end
        }
      end
    end
  end
end
