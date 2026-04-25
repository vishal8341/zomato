class RestaurantSearchService
  RESULT_LIMIT = 20

  def self.call(query:, scope: Restaurant.all, cursor: nil)
    new(query: query, scope: scope, cursor: cursor).call
  end

  def initialize(query:, scope:, cursor:)
    @query = query.to_s.strip
    @scope = scope
    @cursor = cursor || {}
    @errors = []
  end

  def call
    return failure("Query must be present") if @query.blank?

    pattern = "%#{sanitize_like(@query.downcase)}%"

    restaurants = @scope
                  .select(:id, :name, :cuisine, :rating, :location)
                  .where(search_sql, pattern: pattern)
                  .yield_self { |relation| apply_cursor(relation) }
                  .order(rating: :desc, id: :asc)
                  .limit(RESULT_LIMIT)

    success(restaurants)
  end

  private

  def search_sql
    if ActiveRecord::Base.connection.adapter_name.downcase.include?("postgres")
      "name ILIKE :pattern OR cuisine ILIKE :pattern"
    else
      "LOWER(name) LIKE :pattern OR LOWER(cuisine) LIKE :pattern"
    end
  end

  def sanitize_like(value)
    ActiveRecord::Base.sanitize_sql_like(value.to_s.strip)
  end

  def apply_cursor(relation)
    last_rating = @cursor[:last_rating]
    last_id = @cursor[:last_id]
    return relation if last_rating.blank? || last_id.blank?

    relation.where(
      "rating < :last_rating OR (rating = :last_rating AND id > :last_id)",
      last_rating: last_rating.to_f,
      last_id: last_id.to_i
    )
  end

  def success(restaurants)
    {
      success: true,
      data: restaurants,
      errors: []
    }
  end

  def failure(message)
    @errors << message
    {
      success: false,
      data: Restaurant.none,
      errors: @errors.uniq
    }
  end
end
