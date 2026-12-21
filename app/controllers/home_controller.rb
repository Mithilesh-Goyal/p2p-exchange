class HomeController < ApplicationController
  skip_before_action :authenticate_user!

  def index
    return unless user_signed_in?

    @ready = current_user.ready_to_transact?
    @my_open_requests = current_user.exchange_requests.available.count
    @pending_offers = Offer.pending.joins(:exchange_request).where(exchange_requests: { user_id: current_user.id }).count
    @nearby = ExchangeRequest.available.where.not(user_id: current_user.id)
    city = current_user.profile&.city
    @nearby = @nearby.in_city(city) if city.present?
    @nearby = @nearby.includes(user: :profile).order(created_at: :desc).limit(3)
  end
end
