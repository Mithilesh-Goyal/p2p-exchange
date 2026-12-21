class OffersController < ApplicationController
  before_action :set_offer, only: %i[accept decline withdraw complete share_phone unshare_phone]

  def index
    @received = Offer.joins(:exchange_request).where(exchange_requests: { user_id: current_user.id })
                     .includes(:exchange_request, responder: :profile).order(created_at: :desc)
    @sent = current_user.sent_offers.includes(exchange_request: { user: :profile }).order(created_at: :desc)
  end

  def create
    request = ExchangeRequest.find(params[:exchange_request_id])
    @offer = request.offers.new(responder: current_user, message: params.dig(:offer, :message))
    authorize @offer
    if @offer.save
      redirect_to offers_path, notice: t("flash.offer_sent")
    else
      redirect_to request, alert: @offer.errors.full_messages.to_sentence
    end
  end

  def accept
    authorize @offer
    @offer.accept!
    redirect_to offers_path, notice: t("flash.offer_accepted")
  rescue ActiveRecord::RecordInvalid
    redirect_to offers_path, alert: t("flash.offer_not_acceptable")
  end

  def decline
    authorize @offer
    @offer.decline!
    redirect_to offers_path, notice: t("flash.offer_declined")
  end

  def withdraw
    authorize @offer
    @offer.withdraw!
    redirect_to offers_path, notice: t("flash.offer_withdrawn")
  end

  def complete
    authorize @offer
    @offer.confirm_done!(current_user)
    redirect_to offers_path, notice: @offer.completed? ? t("flash.exchange_complete") : t("flash.exchange_waiting")
  end

  def share_phone
    authorize @offer
    @offer.share_phone!(current_user)
    redirect_back_or_to offers_path, notice: @offer.phones_visible? ? t("flash.phones_visible") : t("flash.phone_share_saved")
  end

  def unshare_phone
    authorize @offer
    @offer.unshare_phone!(current_user)
    redirect_back_or_to offers_path, notice: t("flash.phone_unshared")
  end

  private

  def set_offer
    @offer = Offer.find(params[:id])
  end
end
