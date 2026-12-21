class ExchangeRequestsController < ApplicationController
  before_action :require_ready_profile, only: %i[new create]
  before_action :set_request, only: %i[show edit update cancel]

  # Browse what others need. Only first names and the city/area are shown.
  def index
    @exchange_requests = ExchangeRequest.available.includes(user: :profile).where.not(user_id: current_user.id)
    @exchange_requests = @exchange_requests.where(direction: params[:direction]) if ExchangeRequest.directions.key?(params[:direction])
    # With no filters chosen yet, start with the person's own city; "Show all cities" clears it.
    filters_chosen = %i[direction city min max].any? { |key| params.key?(key) }
    @city = params[:city].presence || (current_user.profile&.city.presence unless filters_chosen)
    @exchange_requests = @exchange_requests.in_city(@city) if @city.present?
    @exchange_requests = @exchange_requests.where(amount_inr: params[:min].to_i..) if params[:min].present?
    @exchange_requests = @exchange_requests.where(amount_inr: ..params[:max].to_i) if params[:max].present?
    @exchange_requests = @exchange_requests.order(created_at: :desc).limit(50)
  end

  def mine
    @exchange_requests = current_user.exchange_requests.includes(offers: { responder: :profile }).order(created_at: :desc)
  end

  def show
    @offer = Offer.new
    @existing_offer = @exchange_request.offers.find_by(responder: current_user)
    @matches = @exchange_request.matches.includes(user: :profile).limit(5) if @exchange_request.user_id == current_user.id && @exchange_request.available?
  end

  def new
    @exchange_request = current_user.exchange_requests.new(city: current_user.profile&.city)
    @exchange_request.direction = params[:direction] if ExchangeRequest.directions.key?(params[:direction])
    authorize @exchange_request, :create?
  end

  def create
    @exchange_request = current_user.exchange_requests.new(request_params)
    authorize @exchange_request, :create?
    if @exchange_request.save
      redirect_to @exchange_request, notice: t("flash.request_posted")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    authorize @exchange_request, :update?
  end

  def update
    authorize @exchange_request, :update?
    if @exchange_request.update(request_params)
      redirect_to @exchange_request, notice: t("flash.request_updated")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def cancel
    authorize @exchange_request, :cancel?
    @exchange_request.cancel!
    redirect_to mine_exchange_requests_path, notice: t("flash.request_cancelled")
  end

  private

  def set_request
    @exchange_request = ExchangeRequest.find(params[:id])
  end

  def request_params
    params.expect(exchange_request: %i[direction amount_inr city area note])
  end

  def require_ready_profile
    return if current_user.ready_to_transact?

    redirect_to edit_profile_path, alert: t("flash.profile_incomplete")
  end
end
