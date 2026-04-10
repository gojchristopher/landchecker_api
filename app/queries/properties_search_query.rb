class PropertiesSearchQuery
  def initialize(scope:, params:)
    @scope = scope
    @params = params
  end

  def call
    relation = @scope
    relation = relation.search_text(@params[:q]) if @params[:q].present?
    relation = apply_price_filters(relation)
    relation = apply_bedrooms(relation)
    relation = relation.where(property_type: @params[:property_type].to_s.strip) if @params[:property_type].to_s.strip.present?
    relation = apply_location(relation)
    relation
  end

  private

  def apply_price_filters(relation)
    min_cents = parse_price_cents(@params[:min_price] || @params[:min_price_cents])
    max_cents = parse_price_cents(@params[:max_price] || @params[:max_price_cents])
    relation = relation.where("price_cents >= ?", min_cents) if min_cents.present?
    relation = relation.where("price_cents <= ?", max_cents) if max_cents.present?
    relation
  end

  def apply_bedrooms(relation)
    bedrooms = parse_integer(@params[:bedrooms])
    return relation if bedrooms.blank?
    return relation.where("bedrooms >= ?", bedrooms) if bedrooms >= 4
    relation.where(bedrooms: bedrooms)
  end

  def apply_location(relation)
    lat = parse_float(@params[:lat])
    lng = parse_float(@params[:lng])
    radius = parse_float(@params[:radius_km])
    return relation unless lat.present? && lng.present? && radius.present?
    relation.within_radius_km(lat, lng, radius)
  end

  def parse_float(value)
    return nil if value.blank?
    Float(value)
  rescue ArgumentError, TypeError
    nil
  end

  def parse_price_cents(value)
    return nil if value.blank?
    numeric = value.to_s.delete(",").strip
    return nil unless numeric.match?(/\A\d+(\.\d{1,2})?\z/)
    (BigDecimal(numeric) * 100).to_i
  end

  def parse_integer(value)
    return nil if value.blank?
    s = value.to_s.strip
    return nil unless s.match?(/\A\d+\z/)
    s.to_i
  end
end
